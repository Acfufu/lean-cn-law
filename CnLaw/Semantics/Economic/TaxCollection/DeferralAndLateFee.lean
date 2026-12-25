import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Kernel.LegalModel.Builders

/-!
# 《中华人民共和国税收征收管理法》第27条、第31条、
第32条、第33条 · 延期申报与预缴、延期缴纳、
滞纳金与擅自减免决定无效

2015-04-24 修正施行。原文逐字核对仓库固定镜像的逐条
规范层（CnLawNational.N.Economic.S012），全法共94条。

本专题核四条：第27条纳税人、扣缴义务人不能按期
办理纳税申报或者报送代扣代缴、代收代缴税款报告表
时经税务机关核准延期申报，及经核准延期者应当在
纳税期内按照上期实际缴纳的税额或者税务机关核定的
税额预缴税款并在核准延期内结算；第31条第1款缴纳和解缴期限及第2款纳税人因有特殊困难不能
按期缴纳税款时经省、自治区、直辖市国家税务局、
地方税务局批准延期缴纳、最长不得超过三个月；
第32条纳税人未按照规定期限缴纳税款、扣缴义务人
未按照规定期限解缴税款任一成立时责令限期缴纳，并从滞纳税款之日起按日加收
滞纳税款万分之五的滞纳金；第33条第1款依法办理减免与第2款地方各级
人民政府、各级人民政府主管部门、单位和个人违反
法律、行政法规规定擅自作出的减税、免税决定无效，税务机关不得执行并向上级税务机关报告。

既有登记第35、38、39、40、51、52、88条不重证；
在审专题涉及的核定、保全、强制执行、检查与罚则
条款亦不在本专题内，其余条款不在本专题内。

资格类判断一律三态（强克莱尼语义）：未定只在可能
影响结果时传播，任一合取要件被否定时合取即被否定。
金额与期限月数用有理数表示；预缴只校验被选定的
预缴依据金额，未被选定的另一金额不参与计算，
其取值（含负数）不影响结果。前提不成立时金额类
函数不产生结果，不把本条不适用编码为零金额。
-/

namespace CnLaw.Semantics.Economic.TaxCollection.DeferralAndLateFee
open CnLaw CnLaw.Organization

/-- 第27条第1款延期申报：纳税人、扣缴义务人不能按期
办理纳税申报或者报送代扣代缴、代收代缴税款报告表
的，经税务机关核准，可以延期申报。主体、不能按期
与税务机关核准三要件须同时成立。 -/
@[legal_model] def deferredFilingEligibility :
    LegalModel (FactStatus → FactStatus → FactStatus →
      FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_05_012", "2015-04-24", 27, "1"⟩,
        "纳税人、扣缴义务人不能按期办理纳税申报或者报送代扣代缴、代收代缴税款报告表的，经税务机关核准，可以延期申报。"⟩
     methods := [.literal]
     conclusion := "纳税人、扣缴义务人不能按期办理纳税申报或者报送代扣代缴、代收代缴税款报告表且经税务机关核准的，可以延期申报。"
     scopeNote := "只判定依本款延期申报的资格；核准的延长期限长度与申报内容不在本模型内。任一要件被否定即不依本款延期申报，不判断其他法律下的延期安排。"
     externalFacts := ["是否为纳税人或者扣缴义务人",
       "是否不能按期办理纳税申报或者报送代扣代缴、代收代缴税款报告表",
       "是否经税务机关核准延期申报"] },
   fun taxpayerOrWithholdingAgent cannotFileOnTime approved =>
     (taxpayerOrWithholdingAgent.and cannotFileOnTime).and
       approved⟩

theorem deferredFilingEligibility_established_iff
    (a b c : FactStatus) :
    deferredFilingEligibility.expected a b c = .established ↔
      a = .established ∧ b = .established ∧
        c = .established := by
  cases a <;> cases b <;> cases c <;> decide

theorem deferredFilingEligibility_negated_iff
    (a b c : FactStatus) :
    deferredFilingEligibility.expected a b c = .negated ↔
      a = .negated ∨ b = .negated ∨ c = .negated := by
  cases a <;> cases b <;> cases c <;> decide

theorem deferredFilingEligibility_undetermined_cases :
    deferredFilingEligibility.expected .established .established
        .undetermined = .undetermined ∧
      deferredFilingEligibility.expected .undetermined .established
        .established = .undetermined ∧
      deferredFilingEligibility.expected .negated .undetermined
        .undetermined = .negated := by
  exact ⟨rfl, rfl, rfl⟩

/-- 第27条第2款预缴税款：经核准延期办理申报、报送
事项的，应当在纳税期内按照上期实际缴纳的税额或者
税务机关核定的税额预缴税款，并在核准的延期内办理
税款结算。本模型只给出预缴金额：核准成立时按被
选定的依据（上期实际缴纳税额或税务机关核定税额）
给出该金额，只校验被选定金额非负；核准被否定或
未定时本款预缴义务不成立或未定，不产生金额，
不编码为零。 -/
@[legal_model] def deferredFilingPrepayment :
    LegalModel (FactStatus → Bool → Rat → Rat → Option Rat) :=
  ⟨{ source := ⟨⟨.registered "cn_05_012", "2015-04-24", 27, "2"⟩,
        "经核准延期办理前款规定的申报、报送事项的，应当在纳税期内按照上期实际缴纳的税额或者税务机关核定的税额预缴税款，并在核准的延期内办理税款结算。"⟩
     methods := [.literal]
     conclusion := "经核准延期办理申报、报送事项的，应当在纳税期内按照上期实际缴纳的税额或者税务机关核定的税额预缴税款。"
     scopeNote := "只给出预缴金额，金额单位与入参税额相同；上期实际缴纳税额与税务机关核定税额二者以何者为预缴依据由外部选定，本模型不决定选择标准；在核准的延期内办理税款结算的结算金额不在本模型内。未被选定的另一金额不参与计算。"
     externalFacts := ["是否经核准延期办理第27条第1款规定的申报、报送事项",
       "预缴依据是否选定为税务机关核定的税额（否则为上期实际缴纳的税额）",
       "上期实际缴纳的税额",
       "税务机关核定的税额"] },
   fun approved useAssessedAmount priorPaidAmount assessedAmount =>
     if approved = .established then
       if useAssessedAmount then
         if 0 ≤ assessedAmount then some assessedAmount else none
       else
         if 0 ≤ priorPaidAmount then some priorPaidAmount else none
     else
       none⟩

theorem deferredFilingPrepayment_prior_paid
    (priorPaidAmount assessedAmount : Rat)
    (h : 0 ≤ priorPaidAmount) :
    deferredFilingPrepayment.expected .established false
        priorPaidAmount assessedAmount =
      some priorPaidAmount := by
  simp [deferredFilingPrepayment, h]

theorem deferredFilingPrepayment_assessed
    (priorPaidAmount assessedAmount : Rat)
    (h : 0 ≤ assessedAmount) :
    deferredFilingPrepayment.expected .established true
        priorPaidAmount assessedAmount =
      some assessedAmount := by
  simp [deferredFilingPrepayment, h]

theorem deferredFilingPrepayment_unchosen_irrelevant
    (priorPaidAmount assessedAmount other : Rat)
    (h : 0 ≤ priorPaidAmount) :
    deferredFilingPrepayment.expected .established false
        priorPaidAmount other =
      deferredFilingPrepayment.expected .established false
        priorPaidAmount assessedAmount ∧
    deferredFilingPrepayment.expected .established true
        other priorPaidAmount =
      deferredFilingPrepayment.expected .established true
        assessedAmount priorPaidAmount := by
  simp [deferredFilingPrepayment, h]

theorem deferredFilingPrepayment_not_approved_none
    (approved : FactStatus) (useAssessedAmount : Bool)
    (priorPaidAmount assessedAmount : Rat)
    (h : approved ≠ .established) :
    deferredFilingPrepayment.expected approved useAssessedAmount
        priorPaidAmount assessedAmount = none := by
  simp [deferredFilingPrepayment, h]

theorem deferredFilingPrepayment_negative_chosen_none
    (priorPaidAmount assessedAmount : Rat) :
    (priorPaidAmount < 0 →
      deferredFilingPrepayment.expected .established false
          priorPaidAmount assessedAmount = none) ∧
    (assessedAmount < 0 →
      deferredFilingPrepayment.expected .established true
          priorPaidAmount assessedAmount = none) := by
  constructor <;> intro h <;>
    simp [deferredFilingPrepayment, Rat.not_le.mpr h]

theorem deferredFilingPrepayment_result_nonneg
    (approved : FactStatus) (useAssessedAmount : Bool)
    (priorPaidAmount assessedAmount result : Rat)
    (h : deferredFilingPrepayment.expected approved
      useAssessedAmount priorPaidAmount assessedAmount =
        some result) :
    approved = .established ∧ 0 ≤ result ∧
      (result = priorPaidAmount ∨ result = assessedAmount) := by
  simp only [deferredFilingPrepayment] at h
  split at h
  · rename_i hApproved
    split at h
    · split at h
      · rename_i hNonneg
        simp only [Option.some.injEq] at h
        exact ⟨hApproved, h ▸ hNonneg, Or.inr h.symm⟩
      · simp at h
    · split at h
      · rename_i hNonneg
        simp only [Option.some.injEq] at h
        exact ⟨hApproved, h ▸ hNonneg, Or.inl h.symm⟩
      · simp at h
  · simp at h

/-- 第31条第2款延期缴纳：纳税人因有特殊困难，不能
按期缴纳税款的，经省、自治区、直辖市国家税务局、
地方税务局批准，可以延期缴纳税款，但是最长不得
超过三个月。本模型给出获准延期的月数：主体为
纳税人、特殊困难、因该困难不能按期缴纳与省级税务机关
批准四要件同时成立，且月数大于零、不超过三个月
时给出该月数；恰为三个月在上限之内，超过三个月
（哪怕只超过半个月）不产生结果。 -/
@[legal_model] def deferredPaymentMonths :
    LegalModel (FactStatus → FactStatus → FactStatus →
      FactStatus → Rat → Option Rat) :=
  ⟨{ source := ⟨⟨.registered "cn_05_012", "2015-04-24", 31, "2"⟩,
        "纳税人因有特殊困难，不能按期缴纳税款的，经省、自治区、直辖市国家税务局、地方税务局批准，可以延期缴纳税款，但是最长不得超过三个月。"⟩
     methods := [.literal]
     conclusion := "纳税人因有特殊困难不能按期缴纳税款且经省、自治区、直辖市国家税务局、地方税务局批准的，可以延期缴纳税款，延期最长不得超过三个月。"
     scopeNote := "只给出获准延期的月数（有理数，可表示半个月等分数月）；三个月的起算日与到期日的历法计算、延期期间滞纳金是否加收不在本模型内。扣缴义务人不在本款主体范围内。"
     externalFacts := ["是否为纳税人",
       "是否有特殊困难",
       "是否因该特殊困难不能按期缴纳税款",
       "是否经省、自治区、直辖市国家税务局、地方税务局批准延期缴纳税款",
       "获准延期的月数"] },
   fun taxpayer specialDifficulty cannotPayOnTimeDueToDifficulty approved months =>
     if taxpayer = .established ∧
         specialDifficulty = .established ∧
         cannotPayOnTimeDueToDifficulty = .established ∧
         approved = .established ∧ 0 < months ∧ months ≤ 3 then
       some months
     else
       none⟩

theorem deferredPaymentMonths_some_iff
    (a b c d : FactStatus) (months : Rat) :
    deferredPaymentMonths.expected a b c d months =
        some months ↔
      a = .established ∧ b = .established ∧
        c = .established ∧ d = .established ∧
        0 < months ∧ months ≤ 3 := by
  simp only [deferredPaymentMonths]
  split
  · rename_i h; simp [h]
  · rename_i h; simp [h]

theorem deferredPaymentMonths_result_bounds
    (a b c d : FactStatus) (months result : Rat)
    (h : deferredPaymentMonths.expected a b c d months =
      some result) :
    result = months ∧ 0 < result ∧ result ≤ 3 ∧
      a = .established ∧ b = .established ∧
      c = .established ∧ d = .established := by
  simp only [deferredPaymentMonths] at h
  split at h
  · rename_i hv
    simp only [Option.some.injEq] at h
    exact ⟨h.symm, h ▸ hv.2.2.2.2.1, h ▸ hv.2.2.2.2.2,
      hv.1, hv.2.1, hv.2.2.1, hv.2.2.2.1⟩
  · simp at h

theorem deferredPaymentMonths_boundary :
    deferredPaymentMonths.expected .established .established
        .established .established 3 = some 3 ∧
      deferredPaymentMonths.expected .established .established
        .established .established (7 / 2) = none ∧
      deferredPaymentMonths.expected .established .established
        .established .established (5 / 2) = some (5 / 2) ∧
      deferredPaymentMonths.expected .established .established
        .established .established 0 = none ∧
      deferredPaymentMonths.expected .established .established
        .established .established (-1) = none := by
  decide +kernel

theorem deferredPaymentMonths_unmet_none
    (a b c d : FactStatus) (months : Rat)
    (h : a ≠ .established ∨ b ≠ .established ∨
      c ≠ .established ∨ d ≠ .established) :
    deferredPaymentMonths.expected a b c d months = none := by
  simp only [deferredPaymentMonths]
  rw [ite_eq_right]
  rintro ⟨ha, hb, hc, hd, -⟩
  rcases h with h | h | h | h
  · exact h ha
  · exact h hb
  · exact h hc
  · exact h hd

/-- 第32条滞纳金：纳税人未按照规定期限缴纳税款的，
扣缴义务人未按照规定期限解缴税款的，税务机关除
责令限期缴纳外，从滞纳税款之日起，按日加收滞纳
税款万分之五的滞纳金。两种逾期情形是并列触发，
各有独立输入；任一成立时滞纳金为滞纳税款乘以
滞纳天数再乘以万分之五。两种情形均被否定或未定
时本条不适用或未定，不产生金额，不编码为零；
滞纳税款为负属非法输入，不产生结果。 -/
@[legal_model] def lateFee :
    LegalModel (FactStatus → FactStatus → Rat → Nat →
      Option Rat) :=
  ⟨{ source := ⟨⟨.registered "cn_05_012", "2015-04-24", 32, "1"⟩,
        "纳税人未按照规定期限缴纳税款的，扣缴义务人未按照规定期限解缴税款的，税务机关除责令限期缴纳外，从滞纳税款之日起，按日加收滞纳税款万分之五的滞纳金。"⟩
     methods := [.literal]
     conclusion := "纳税人未按照规定期限缴纳税款或者扣缴义务人未按照规定期限解缴税款的，从滞纳税款之日起按日加收滞纳税款万分之五的滞纳金。"
     scopeNote := "只给出滞纳金金额，单位与滞纳税款相同；滞纳天数以从滞纳税款之日起算的天数编码，起止日的历法认定与责令限期缴纳的期限不在本模型内。延期缴纳获准期间是否加收滞纳金不在本模型内。"
     externalFacts := ["纳税人是否未按照规定期限缴纳税款",
       "扣缴义务人是否未按照规定期限解缴税款",
       "滞纳税款金额",
       "从滞纳税款之日起算的滞纳天数"] },
   fun taxpayerLate withholdingAgentLate overdueAmount days =>
     if (taxpayerLate = .established ∨
           withholdingAgentLate = .established) ∧
         0 ≤ overdueAmount then
       some (overdueAmount * days * (5 / 10000))
     else
       none⟩

theorem lateFee_formula
    (a b : FactStatus) (amount : Rat) (days : Nat)
    (hTrigger : a = .established ∨ b = .established)
    (hAmount : 0 ≤ amount) :
    lateFee.expected a b amount days =
      some (amount * days * (5 / 10000)) := by
  simp [lateFee, hTrigger, hAmount]

theorem lateFee_either_trigger_alone
    (amount : Rat) (days : Nat) (hAmount : 0 ≤ amount) :
    lateFee.expected .established .undetermined amount days =
        some (amount * days * (5 / 10000)) ∧
      lateFee.expected .undetermined .established amount days =
        some (amount * days * (5 / 10000)) ∧
      lateFee.expected .established .negated amount days =
        some (amount * days * (5 / 10000)) := by
  refine ⟨?_, ?_, ?_⟩ <;> simp [lateFee, hAmount]

theorem lateFee_no_trigger_none
    (a b : FactStatus) (amount : Rat) (days : Nat)
    (h : a ≠ .established ∧ b ≠ .established) :
    lateFee.expected a b amount days = none := by
  simp only [lateFee]
  rw [ite_eq_right]
  rintro ⟨hTrigger, -⟩
  rcases hTrigger with hTrigger | hTrigger
  · exact h.1 hTrigger
  · exact h.2 hTrigger

theorem lateFee_negative_amount_none
    (a b : FactStatus) (amount : Rat) (days : Nat)
    (h : amount < 0) :
    lateFee.expected a b amount days = none := by
  simp only [lateFee]
  rw [ite_eq_right]
  rintro ⟨-, hAmount⟩
  exact absurd hAmount (Rat.not_le.mpr h)

theorem lateFee_result_nonneg
    (a b : FactStatus) (amount : Rat) (days : Nat)
    (result : Rat)
    (h : lateFee.expected a b amount days = some result) :
    0 ≤ result ∧
      result = amount * days * (5 / 10000) := by
  simp only [lateFee] at h
  split at h
  · rename_i hv
    simp only [Option.some.injEq] at h
    refine ⟨?_, h.symm⟩
    rw [← h]
    have hDays : (0 : Rat) ≤ days := by
      exact_mod_cast Nat.zero_le days
    have hRate : (0 : Rat) ≤ 5 / 10000 := by decide +kernel
    exact Rat.mul_nonneg (Rat.mul_nonneg hv.2 hDays) hRate
  · simp at h

theorem lateFee_monotone_days
    (a b : FactStatus) (amount : Rat) (daysA daysB : Nat)
    (feeA feeB : Rat)
    (hAmount : 0 ≤ amount) (hDays : daysA ≤ daysB)
    (hA : lateFee.expected a b amount daysA = some feeA)
    (hB : lateFee.expected a b amount daysB = some feeB) :
    feeA ≤ feeB := by
  have hFeeA := (lateFee_result_nonneg a b amount daysA feeA hA).2
  have hFeeB := (lateFee_result_nonneg a b amount daysB feeB hB).2
  rw [hFeeA, hFeeB]
  have hCast : (daysA : Rat) ≤ daysB := by exact_mod_cast hDays
  have hRate : (0 : Rat) ≤ 5 / 10000 := by decide +kernel
  have h1 : amount * daysA ≤ amount * daysB :=
    Rat.mul_le_mul_of_nonneg_left hCast hAmount
  exact Rat.mul_le_mul_of_nonneg_right h1 hRate

theorem lateFee_boundary_values :
    lateFee.expected .established .negated 20000 1 = some 10 ∧
      lateFee.expected .negated .established 20000 2 = some 20 ∧
      lateFee.expected .established .negated 20000 0 = some 0 ∧
      lateFee.expected .established .negated 0 365 = some 0 ∧
      lateFee.expected .negated .negated 20000 1 = none ∧
      lateFee.expected .undetermined .undetermined 20000 1 =
        none := by
  decide +kernel

/-- 第33条第2款擅自减免决定无效：地方各级人民政府、
各级人民政府主管部门、单位和个人违反法律、行政
法规规定，擅自作出的减税、免税决定无效，税务
机关不得执行，并向上级税务机关报告。本模型判定
决定是否依本款无效：作出决定的主体属于条文列举
范围与违反法律、行政法规规定擅自作出减税、免税
决定两要件同时成立时无效。 -/
@[legal_model] def unauthorizedReliefDecisionVoid :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_05_012", "2015-04-24", 33, "2"⟩,
        "地方各级人民政府、各级人民政府主管部门、单位和个人违反法律、行政法规规定，擅自作出的减税、免税决定无效"⟩
     methods := [.literal]
     conclusion := "地方各级人民政府、各级人民政府主管部门、单位和个人违反法律、行政法规规定擅自作出的减税、免税决定无效。"
     scopeNote := "只判定决定是否依本款无效；税务机关不得执行并向上级税务机关报告的后续义务不在本模型内。任一要件被否定只表示不依本款无效，不判断该决定是否因其他规定无效或有效。"
     externalFacts :=
       ["作出减税、免税决定的主体是否为地方各级人民政府、各级人民政府主管部门、单位或者个人",
        "该决定是否为违反法律、行政法规规定擅自作出的减税、免税决定"] },
   fun listedActor unauthorizedReliefDecision =>
     listedActor.and unauthorizedReliefDecision⟩

theorem unauthorizedReliefDecisionVoid_established_iff
    (a b : FactStatus) :
    unauthorizedReliefDecisionVoid.expected a b = .established ↔
      a = .established ∧ b = .established := by
  cases a <;> cases b <;> decide

theorem unauthorizedReliefDecisionVoid_negated_iff
    (a b : FactStatus) :
    unauthorizedReliefDecisionVoid.expected a b = .negated ↔
      a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

theorem unauthorizedReliefDecisionVoid_undetermined_cases :
    unauthorizedReliefDecisionVoid.expected .established
        .undetermined = .undetermined ∧
      unauthorizedReliefDecisionVoid.expected .undetermined
        .established = .undetermined ∧
      unauthorizedReliefDecisionVoid.expected .negated
        .undetermined = .negated := by
  exact ⟨rfl, rfl, rfl⟩

/- 《中华人民共和国税收征收管理法》2015-04-24 修正施行
https://fgk.chinatax.gov.cn/zcfgk/c100009/c5195081/content.html
下列类型区分法律效果和期限、计量参数。各款独立核对，抽取中的改述只按
明示整句对应原文。词条表示在相应主体和条件下的效果。解码只读取事项，
主体、条件、时点、数量由投影分别校验，任何一项均不能用引句代替。第33条第2款的无效与后续义务分别定位。 -/
@[legal_model, legal_non_action] inductive TaxConsequence where
  | filingExtensionPermission
  | prepaymentDueDuringTaxPeriod
  | settlementDueDuringExtension
  | paymentDeadline
  | remittanceDeadline
  | paymentExtensionLimit (months : Nat)
  | deadlineOrderRequired
  | dailySurchargeRate (perTenThousand : Nat)
  | lawfulReliefProcedureRequired
  | reliefDecisionVoid
  | executionForbidden
  | superiorReportRequired
  deriving DecidableEq, Repr

@[legal_model] def filingPermission : LegalModel (List TaxConsequence) :=
  deferredFilingEligibility.reading.source.literalModel
    "不能按期申报或报送的纳税人、扣缴义务人经税务机关核准可以延期申报。"
    "第27条第1款只涉及申报延期，不据此变更缴款期限。"
    [.filingExtensionPermission]

@[legal_model] def filingTerms : LegalModel.EnumerationMapping filingPermission :=
  filingPermission.mapAtoms [("纳税人、扣缴义务人不能按期办理纳税申报或者报送代扣代缴、代收代缴税款报告表的，经税务机关核准，可以延期申报", .filingExtensionPermission)]

@[norm_projection] def filingProjection : LegalModel.EnumerationProjection filingPermission :=
  filingTerms.statement .permission "纳税人、扣缴义务人"
    (decode := filingTerms.decodeWrapped "纳税人、扣缴义务人不能按期办理纳税申报或者报送代扣代缴、代收代缴税款报告表的，" "")
    (wrongActors := ["税务机关"])
    (prerequisites := ["不能按期办理纳税申报或者报送代扣代缴、代收代缴税款报告表"])
    (variants := [((fun _ => "可以延期申报"), none)])

@[legal_model] def filingDuties : LegalModel (List TaxConsequence) :=
  deferredFilingPrepayment.reading.source.literalModel
    "获准延期者在纳税期内按上期实缴额或机关核定额预缴，并在核准延期内结算。"
    "第27条第2款两项义务并存，不决定预缴依据的选择或结算金额。"
    [.prepaymentDueDuringTaxPeriod, .settlementDueDuringExtension]

@[legal_model] def filingDutyTerms : LegalModel.EnumerationMapping filingDuties :=
  filingDuties.mapAtoms
    [("经核准延期办理前款规定的申报、报送事项的，应当在纳税期内按照上期实际缴纳的税额或者税务机关核定的税额预缴税款",
      .prepaymentDueDuringTaxPeriod),
     ("并在核准的延期内办理税款结算", .settlementDueDuringExtension)]

@[norm_projection] def filingDutyProjection : LegalModel.EnumerationProjection filingDuties :=
  filingDutyTerms.statement .duty "经核准延期办理申报、报送事项的纳税人、扣缴义务人"
    (decode := filingDutyTerms.decodeWrappedParts "，并"
      [("经核准延期办理前款规定的申报、报送事项的，应当", ""), ("并", "")])
    (wrongActors := ["税务机关"])
    (prerequisites := ["经核准延期办理申报、报送事项"])
    (proceduralTiming := some "纳税期内预缴，核准的延期内办理结算")
    (quantityConstraint := some "上期实际缴纳的税额或者税务机关核定的税额")
    (variants := [((fun _ => "在纳税期内按照上期实际缴纳的税额或者税务机关核定的税额预缴税款"), none)])

/-- 第27条第2款两项义务共同取决于前款事项已获准延期这一事实。
选定基数无可用金额时仍须区分义务是否适用。 -/
@[legal_model] def filingObligations : LegalModel (FactStatus → Option (List TaxConsequence)) :=
  filingDuties.reading.source.literalModel
    "经核准延期办理前款事项的，预缴和结算两项义务同时适用。"
    "仅判断第27条第2款的适用，不从预缴金额缺失推断未核准。"
    (fun approved => match approved with
      | .established => some filingDuties.expected
      | .negated => some []
      | .undetermined => none)
    (supporting := [.related filingPermission.reading.source "前款所指申报、报送事项"])
    (externalFacts := ["是否经核准延期办理前款规定的申报、报送事项"])

theorem filingObligations_cases (a : FactStatus) :
    let duties := filingObligations.expected a
    (duties = some [.prepaymentDueDuringTaxPeriod, .settlementDueDuringExtension] ↔
      a = .established) ∧
    (duties = some [] ↔ a = .negated) ∧
    (duties = none ↔ a = .undetermined) := by
  cases a <;> decide

theorem filingObligations_prepayment (a : FactStatus) (useAssessed : Bool) (prior assessed : Rat) :
    let basis := if useAssessed then assessed else prior
    deferredFilingPrepayment.expected a useAssessed prior assessed = some basis ↔
      filingObligations.expected a = some [.prepaymentDueDuringTaxPeriod, .settlementDueDuringExtension] ∧
      0 ≤ basis := by
  dsimp only
  rw [(filingObligations_cases a).1]
  cases a <;> cases useAssessed <;> simp [deferredFilingPrepayment]

@[legal_model] def paymentDeadlines : LegalModel (List TaxConsequence) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_012", "2015-04-24"⟩ 31 "1"
    "纳税人、扣缴义务人按照法律、行政法规规定或者税务机关依照法律、行政法规的规定确定的期限，缴纳或者解缴税款。").literalModel
    "纳税人缴纳、扣缴义务人解缴均须遵守法定或税务机关依法确定的期限。"
    "第31条第1款不直接给出末日。各路径以该笔税款实际适用的期限为准。"
    [.paymentDeadline, .remittanceDeadline]

@[legal_model] def deadlineTerms : LegalModel.EnumerationMapping paymentDeadlines :=
  paymentDeadlines.mapEntries
    [("纳税人、扣缴义务人按照法律、行政法规规定或者税务机关依照法律、行政法规的规定确定的期限，缴纳或者解缴税款",
      [.paymentDeadline, .remittanceDeadline])]

@[norm_projection] def deadlineProjection : LegalModel.EnumerationProjection paymentDeadlines :=
  deadlineTerms.statement .duty "纳税人、扣缴义务人"
    (decode := deadlineTerms.decodeExact
      "按照法律、行政法规规定或者税务机关依法确定的期限缴纳或者解缴税款"
      "纳税人、扣缴义务人按照法律、行政法规规定或者税务机关依照法律、行政法规的规定确定的期限，缴纳或者解缴税款")
    (proceduralTiming := some "法律、行政法规规定或者税务机关依法确定的期限")
    (wrongActors := ["纳税人"])
    (variants := [((fun _ => "按照法律、行政法规规定或者税务机关依法确定的期限缴纳税款"), none)])

@[legal_model] def paymentLimit : LegalModel (List TaxConsequence) :=
  deferredPaymentMonths.reading.source.literalModel
    "纳税人因特殊困难不能按期缴纳且经本款列明机关批准的，可以延期，最长三个月。"
    "第31条第2款限纳税人，不将申请等同批准，不换算成固定日数。"
    [.paymentExtensionLimit 3]

@[legal_model] def limitTerms : LegalModel.EnumerationMapping paymentLimit :=
  paymentLimit.mapAtoms
    [("纳税人因有特殊困难，不能按期缴纳税款的，经省、自治区、直辖市国家税务局、地方税务局批准，可以延期缴纳税款，但是最长不得超过三个月",
      .paymentExtensionLimit 3)]

@[norm_projection] def limitProjection : LegalModel.EnumerationProjection paymentLimit :=
  limitTerms.statement .permission "纳税人"
    (decode := limitTerms.decodeExact
      "经省、自治区、直辖市国家税务局、地方税务局批准，可以延期缴纳税款"
      "纳税人因有特殊困难，不能按期缴纳税款的，经省、自治区、直辖市国家税务局、地方税务局批准，可以延期缴纳税款，但是最长不得超过三个月")
    (prerequisites := ["因有特殊困难，不能按期缴纳税款"])
    (proceduralTiming := some "最长不得超过三个月")
    (quantityConstraint := some "最长不得超过三个月")
    (wrongActors := ["扣缴义务人"])

@[legal_model] def lateConsequences : LegalModel (List TaxConsequence) :=
  lateFee.reading.source.literalModel
    "逾期缴纳或解缴时税务机关责令限期缴纳，并自滞纳之日起按日加收滞纳税款万分之五。"
    "第32条两项并列。抽取关系标签不裁定滞纳金性质，日率另核数量字段。"
    [.deadlineOrderRequired, .dailySurchargeRate 5]

@[legal_model] def lateTerms : LegalModel.EnumerationMapping lateConsequences :=
  lateConsequences.mapAtoms
    [("纳税人未按照规定期限缴纳税款的，扣缴义务人未按照规定期限解缴税款的，税务机关除责令限期缴纳外",
      .deadlineOrderRequired),
     ("从滞纳税款之日起，按日加收滞纳税款万分之五的滞纳金", .dailySurchargeRate 5)]

@[norm_projection] def lateProjection : LegalModel.EnumerationProjection lateConsequences :=
  lateTerms.statement .penalty "税务机关"
    (decode := fun text => do
      let [first, second] := text.splitOn "，并" | none
      let order ← lateTerms.decodeWrapped
        "纳税人未按照规定期限缴纳税款的，扣缴义务人未按照规定期限解缴税款的，税务机关除" "外" first
      let fee ← lateTerms.decodeExact "从滞纳税款之日起按日加收滞纳金"
        "从滞纳税款之日起，按日加收滞纳税款万分之五的滞纳金" second
      return order ++ fee)
    (prerequisites := ["纳税人未按照规定期限缴纳税款，或者扣缴义务人未按照规定期限解缴税款"])
    (proceduralTiming := some "从滞纳税款之日起按日")
    (quantityConstraint := some "按日加收滞纳税款万分之五的滞纳金")
    (wrongActors := ["纳税人"])
    (variants := [((fun _ => "从滞纳税款之日起按日加收滞纳金"), none),
      ((fun _ => "责令限期缴纳"), none)])

@[legal_model] def reliefProcedure : LegalModel (List TaxConsequence) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_012", "2015-04-24"⟩ 33 "1"
    "纳税人依照法律、行政法规的规定办理减税、免税。").literalModel
    "纳税人须依法办理减税、免税。" "第33条第1款不据此认定具体优惠资格。"
    [.lawfulReliefProcedureRequired]

@[legal_model] def reliefTerms : LegalModel.EnumerationMapping reliefProcedure :=
  reliefProcedure.mapAtoms [("纳税人依照法律、行政法规的规定办理减税、免税", .lawfulReliefProcedureRequired)]

@[norm_projection] def reliefProjection : LegalModel.EnumerationProjection reliefProcedure :=
  reliefTerms.statement .duty "纳税人"
    (decode := reliefTerms.decodeWrapped "纳税人" "")
    (wrongActors := ["税务机关"])

@[legal_model] def invalidRelief : LegalModel (List TaxConsequence) :=
  unauthorizedReliefDecisionVoid.reading.source.literalModel
    "所列主体违反法律、行政法规规定擅自作出的减税、免税决定无效。"
    "第33条第2款前段仅核决定效力，主体与违法擅决须同时成立。"
    [.reliefDecisionVoid]

@[legal_model] def invalidTerms : LegalModel.EnumerationMapping invalidRelief :=
  invalidRelief.mapAtoms [("地方各级人民政府、各级人民政府主管部门、单位和个人违反法律、行政法规规定，擅自作出的减税、免税决定无效", .reliefDecisionVoid)]

@[norm_projection] def invalidProjection : LegalModel.EnumerationProjection invalidRelief :=
  invalidTerms.statement .effect "地方各级人民政府、各级人民政府主管部门、单位和个人"
    (decode := invalidTerms.decodeExact "违反法律、行政法规规定擅自作出的减税、免税决定无效"
      "地方各级人民政府、各级人民政府主管部门、单位和个人违反法律、行政法规规定，擅自作出的减税、免税决定无效")
    (prerequisites := ["违反法律、行政法规规定擅自作出减税、免税决定"])
    (wrongActors := ["税务机关"])
    (variants := [((fun _ => "违反法律、行政法规规定擅自作出的减税、免税决定有效"), none)])

@[legal_model] def authorityDuties : LegalModel (List TaxConsequence) :=
  (LawSource.SourceText.inEdition ⟨"cn_05_012", "2015-04-24"⟩ 33 "2"
    "税务机关不得执行，并向上级税务机关报告。").literalModel
    "对本款所列主体违法擅作的减免决定，税务机关不得执行，并向上级税务机关报告。"
    "第33条第2款后段承接前段，不推及所有减免决定。"
    [.executionForbidden, .superiorReportRequired]
    (supporting := [.related unauthorizedReliefDecisionVoid.reading.source "前段限定主体与决定"])

@[legal_model] def authorityTerms : LegalModel.EnumerationMapping authorityDuties :=
  authorityDuties.mapEntries
    [("税务机关不得执行，并向上级税务机关报告", [.executionForbidden, .superiorReportRequired])]

@[norm_projection] def authorityProjection : LegalModel.EnumerationProjection authorityDuties :=
  authorityTerms.statement .prohibition "税务机关"
    (decode := authorityTerms.decodeExact "不得执行违反法律、行政法规规定擅自作出的减税、免税决定，并向上级税务机关报告"
      "税务机关不得执行，并向上级税务机关报告")
    (prerequisites := ["地方各级人民政府、各级人民政府主管部门、单位和个人违反法律、行政法规规定擅自作出减税、免税决定"])
    (wrongActors := ["上级税务机关"])
    (variants := [((fun _ => "不得执行违反法律、行政法规规定擅自作出的减税、免税决定"), none)])

/-- 抽取的上限须与资格模型接受的月数区间相符。 -/
theorem paymentLimit_agreement (a b c d : FactStatus) (m : Rat) :
    deferredPaymentMonths.expected a b c d m = some m ↔
      a = .established ∧ b = .established ∧ c = .established ∧ d = .established ∧
      0 < m ∧ ∃ n, paymentLimit.expected = [.paymentExtensionLimit n] ∧ m ≤ (n : Rat) := by
  rw [deferredPaymentMonths_some_iff]
  change _ ↔ _ ∧ _ ∧ _ ∧ _ ∧ _ ∧
    ∃ n, [TaxConsequence.paymentExtensionLimit 3] = [.paymentExtensionLimit n] ∧ m ≤ (n : Rat)
  simp

/-- 第32条单笔一般规则。首项为应责令的适用状态，次项为名义金额（分）。
第52条第1款机关责任致未缴少缴不得加收。实施细则（2016-02-06 修正）
第42条第2款不予批准与第75条一般起算措辞有别，天数交外部核定。
https://www.chinatax.gov.cn/chinatax/n810214/c102374/c102377/c102378/c3575330/content.html -/
@[legal_model] def lateResponse :
    LegalModel (FactStatus → FactStatus → Nat → Nat → FactStatus × Option Rat) :=
  lateFee.reading.source.literalModel
    "任一逾期成立即应责令限期缴纳，按同笔本金和滞纳天数计算一般名义滞纳金。"
    "只核第32条。未定不推定按期，不判断已发令、强制执行、特别禁收或实收额。零天仅是算术边界。"
    (fun taxpayer agent principal days =>
      let trigger := taxpayer.or agent
      match lateConsequences.expected with
      | [.deadlineOrderRequired, .dailySurchargeRate rate] =>
        (trigger, if trigger = .established then
          some ((↑(principal * days * rate) : Rat) / 10000) else none)
      | _ => (.undetermined, none))
    (supporting := [.related paymentDeadlines.reading.source "第31条第1款确定期限依据"])
    (externalFacts := ["纳税人是否逾期缴纳", "扣缴义务人是否逾期解缴",
      "同一笔固定滞纳税款本金（分）", "按适用期限和起止口径核定的该笔滞纳天数"])

/-- 责令状态逐态刻画，未定不从金额缺失反推。 -/
theorem lateResponse_order (a b : FactStatus) (p d : Nat) :
    let order := (lateResponse.expected a b p d).1
    (order = .established ↔ a = .established ∨ b = .established) ∧
    (order = .negated ↔ a = .negated ∧ b = .negated) ∧
    (order = .undetermined ↔ a ≠ .established ∧ b ≠ .established ∧
      (a = .undetermined ∨ b = .undetermined)) := by
  have h : (lateResponse.expected a b p d).1 = a.or b := rfl
  dsimp only
  rw [h]
  cases a <;> cases b <;> decide

/-- 对全部三态组合和非负整数分、天数，先乘后除精确对应原有有理数模型。 -/
theorem lateResponse_amount (a b : FactStatus) (p d : Nat) :
    (lateResponse.expected a b p d).2 = lateFee.expected a b p d := by
  change (if a.or b = .established then some ((↑(p * d * 5) : Rat) / 10000) else none) = _
  have ht : a.or b = .established ↔ a = .established ∨ b = .established := by
    cases a <;> cases b <;> simp [FactStatus.or]
  by_cases h : a = .established ∨ b = .established
  · simp only [ht.mpr h, ite_true]
    rw [lateFee_formula a b p d h Rat.natCast_nonneg]
    simp only [Rat.natCast_mul, Rat.div_def, Rat.mul_assoc]
    rfl
  · rw [lateFee_no_trigger_none a b p d (not_or.mp h)]
    simp [mt ht.mp h]

/-- 决定无效时同时适用两项后续义务。未定保留在外层，空表仅指本款不触发。 -/
@[legal_model] def reliefFollowUp :
    LegalModel (FactStatus → FactStatus → Option (List TaxConsequence)) :=
  authorityDuties.reading.source.literalModel
    "所列主体违法擅作减免决定时，税务机关不得执行，并向上级税务机关报告。"
    "第33条第2款前后段针对同一决定，不依本款无效不能推出可以执行。"
    (fun actor decision =>
      match unauthorizedReliefDecisionVoid.expected actor decision with
      | .established => some authorityDuties.expected
      | .negated => some []
      | .undetermined => none)
    (supporting := [.related unauthorizedReliefDecisionVoid.reading.source "同款前段无效条件"])
    (externalFacts := ["决定者是否属于所列主体", "是否违反法律、行政法规规定擅作减免决定"])

theorem reliefFollowUp_cases (a b : FactStatus) :
    let result := reliefFollowUp.expected a b
    (result = some [.executionForbidden, .superiorReportRequired] ↔
      a = .established ∧ b = .established) ∧
    (result = some [] ↔ a = .negated ∨ b = .negated) ∧
    (result = none ↔ a ≠ .negated ∧ b ≠ .negated ∧
      (a = .undetermined ∨ b = .undetermined)) := by
  cases a <;> cases b <;> decide

end CnLaw.Semantics.Economic.TaxCollection.DeferralAndLateFee
