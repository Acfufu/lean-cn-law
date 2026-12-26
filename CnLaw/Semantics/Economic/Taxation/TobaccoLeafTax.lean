import Init.Omega
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod

/-!
# 《中华人民共和国烟叶税法》全法形式化模型（第1至10条）

2017-12-27 第十二届全国人民代表大会常务委员会第三十一次会议通过，2018-07-01 施行，
同时废止 2006-04-28 国务院公布的《中华人民共和国烟叶税暂行条例》（`cn_05_050`，
权威版别键 `2017-12-27`）。原文逐字核对仓库固定语料 `corpus/national/cn_05_050/articles/`。

本模块完整覆盖全法 10 条正面规则与全部 11 组逐条类型化投影：
- 第1条：纳税人三要件（境内、依照烟草专卖法收购烟叶、单位）强克莱尼三态门控与纳税义务履约判定；
- 第2条：征税对象烟叶法定两类（烤烟叶、晾晒烟叶）；
- 第3条：计税依据为收购烟叶实际支付的价款总额（按分精确汇总）；
- 第4条：百分之二十固定比例税率（含任意正分母有理数税率核对与零分母失败关闭）；
- 第5条：应纳税额精确分子计算（实际支付价款总额乘以税率，不作舍入）；
- 第6条：税务机关依照本法与税收征收管理法征收管理的三态合法性门控；
- 第7条：向烟叶收购地主管税务机关申报缴纳的管辖确定（不预设不同收购地对应不同机关的单射性）；
- 第8条：纳税义务发生时间为收购烟叶的当日；
- 第9条：按月计征与纳税义务发生月终了之日起十五日内申报并缴纳税款的公历日期判定
  （既有跨法期限专题 `StatutoryPeriods.Fiscal` 亦已登记第9条，本模块基于通用公历内核 `Ymd` 补全逐条规范对照）；
- 第10条：2018-07-01 施行与同时废止 2006-04-28 暂行条例的公历生效阶段判定。
-/

namespace CnLaw.Semantics.TobaccoLeafTax
open CnLaw CnLaw.Organization CnLaw.TimePeriod

/-! ## 法源引文（`cn_05_050`，版别 `2017-12-27`） -/

@[legal_source] def art1p1 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_050", "2017-12-27"⟩ (.ordinary 1) "1"
    "在中华人民共和国境内，依照《中华人民共和国烟草专卖法》的规定收购烟叶的单位为烟叶税的纳税人。纳税人应当依照本法规定缴纳烟叶税。"

@[legal_source] def art2p1 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_050", "2017-12-27"⟩ (.ordinary 2) "1"
    "本法所称烟叶，是指烤烟叶、晾晒烟叶。"

@[legal_source] def art3p1 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_050", "2017-12-27"⟩ (.ordinary 3) "1"
    "烟叶税的计税依据为纳税人收购烟叶实际支付的价款总额。"

@[legal_source] def art4p1 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_050", "2017-12-27"⟩ (.ordinary 4) "1"
    "烟叶税的税率为百分之二十。"

@[legal_source] def art5p1 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_050", "2017-12-27"⟩ (.ordinary 5) "1"
    "烟叶税的应纳税额按照纳税人收购烟叶实际支付的价款总额乘以税率计算。"

@[legal_source] def art6p1 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_050", "2017-12-27"⟩ (.ordinary 6) "1"
    "烟叶税由税务机关依照本法和《中华人民共和国税收征收管理法》的有关规定征收管理。"

@[legal_source] def art7p1 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_050", "2017-12-27"⟩ (.ordinary 7) "1"
    "纳税人应当向烟叶收购地的主管税务机关申报缴纳烟叶税。"

@[legal_source] def art8p1 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_050", "2017-12-27"⟩ (.ordinary 8) "1"
    "烟叶税的纳税义务发生时间为纳税人收购烟叶的当日。"

@[legal_source] def art9p1 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_050", "2017-12-27"⟩ (.ordinary 9) "1"
    "烟叶税按月计征，纳税人应当于纳税义务发生月终了之日起十五日内申报并缴纳税款。"

@[legal_source] def art10p1 : LawSource.SourceText :=
  LawSource.SourceText.inEdition ⟨"cn_05_050", "2017-12-27"⟩ (.ordinary 10) "1"
    "本法自2018年7月1日起施行。2006年4月28日国务院公布的《中华人民共和国烟叶税暂行条例》同时废止。"

/-! ## 第2条：法定烟叶种类 -/

/-- 法定烟叶种类（第2条）。 -/
@[legal_model, legal_non_action] inductive LeafKind where
  | flueCured
  | airSunCured
  deriving DecidableEq

@[legal_model] def leafKinds : LegalModel (List LeafKind) :=
  ⟨{ source := art2p1
     methods := [.literal]
     conclusion := "烟叶税征税对象只有烤烟叶、晾晒烟叶两类。"
     scopeNote := "具体收购品级与是否属于该两类的认定由外部事实核定。" },
   [.flueCured, .airSunCured]⟩

@[legal_model] def leafKindsMapping : LegalModel.EnumerationMapping leafKinds where
  entries := [("烤烟叶", [.flueCured]), ("晾晒烟叶", [.airSunCured])]

theorem leafKinds_count : leafKinds.expected.length = 2 := rfl

theorem leafKind_mem_leafKinds (k : LeafKind) : k ∈ leafKinds.expected := by
  cases k <;> simp [leafKinds]

@[legal_model] def art2LeafKindsScopeModel : LegalModel (List LeafKind) :=
  art2p1.literalModel
    "本法所称烟叶，是指烤烟叶、晾晒烟叶。"
    "用于逐条原文—规则机器核验第2条征税对象全句范围定义。"
    [.flueCured, .airSunCured]

@[legal_model] def art2LeafKindsScopeMapping :
    LegalModel.EnumerationMapping art2LeafKindsScopeModel :=
  art2LeafKindsScopeModel.mapAtoms
    [("本法所称烟叶，是指烤烟叶", .flueCured), ("晾晒烟叶", .airSunCured)]

@[norm_projection] def art2LeafKindsProjection :
    LegalModel.EnumerationProjection art2LeafKindsScopeModel :=
  art2LeafKindsScopeMapping.statement .composition "本法"
    (decode := art2LeafKindsScopeMapping.decodeStrippedSplit "、"
      (dropPre := "界定烟叶的范围为") (rePre := "本法所称烟叶，是指"))
    (territorialScope := some "烟叶税征税对象")
    (variants :=
      [(fun _ => "界定烟叶的范围为烤烟叶", some false),
       (fun _ => "界定烟叶的范围为烤烟叶、复烤烟叶", none)])
    (wrongActors := ["税务机关", "纳税人"])

/-! ## 第1条：纳税人要件与缴纳义务 -/

/-- 纳税人地位三态门控（第1条）：境内、依照烟草专卖法规定收购烟叶、
收购者为单位，三要件以强克莱尼合取组合——任一被否定即非纳税人，
无被否定而有未定则未定，不把未定当作不成立。 -/
@[legal_model] def taxpayerStatus :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := art1p1
     methods := [.literal]
     conclusion := "纳税人须同时满足境内、依照烟草专卖法规定收购烟叶、收购者为单位三要件。"
     scopeNote := "三要件的事实认定（收购行为是否合规、主体性质）由外部核定；未定不推定为纳税人或非纳税人。"
     externalFacts := ["收购行为发生地", "收购是否依照烟草专卖法规定", "收购者是否为单位"] },
   fun inChina perMonopolyLaw isUnit =>
     (inChina.and perMonopolyLaw).and isUnit⟩

theorem taxpayer_iff (a b c : FactStatus) :
    taxpayerStatus.expected a b c = .established ↔
      a = .established ∧ b = .established ∧ c = .established := by
  cases a <;> cases b <;> cases c <;> decide

theorem taxpayer_negated_of_any_negated (a b c : FactStatus)
    (h : a = .negated ∨ b = .negated ∨ c = .negated) :
    taxpayerStatus.expected a b c = .negated := by
  cases a <;> cases b <;> cases c <;> simp_all [taxpayerStatus, FactStatus.and]

theorem taxpayer_undetermined_propagates (a b c : FactStatus)
    (h : (a = .undetermined ∨ b = .undetermined ∨ c = .undetermined) ∧
      a ≠ .negated ∧ b ≠ .negated ∧ c ≠ .negated) :
    taxpayerStatus.expected a b c = .undetermined := by
  cases a <;> cases b <;> cases c <;> simp_all [taxpayerStatus, FactStatus.and]

/-- 纳税义务履约判定（第1条第2句）：非纳税人不负本条缴纳义务（履约状态成立）；
纳税人须依照本法规定缴纳烟叶税，未缴纳则违背义务，主体或缴纳事实未定时保持待核。 -/
@[legal_model] def taxPaymentCompliance :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → FactStatus) :=
  art1p1.literalModel
    "纳税人应当依照本法规定缴纳烟叶税；非纳税人不负该缴纳义务，事实未定时保持待核。"
    "缴纳税款的程序、期限与主管机关见第6至9条；本模型仅刻画主体资格与依法缴纳的蕴含关系。"
    (fun inChina perMonopolyLaw isUnit paidPerLaw =>
      (taxpayerStatus.expected inChina perMonopolyLaw isUnit).not.or paidPerLaw)
    (externalFacts := ["收购行为发生地", "收购是否依照烟草专卖法规定", "收购者是否为单位", "是否依照本法规定缴纳烟叶税"])

theorem taxPaymentCompliance_established_iff (a b c p : FactStatus) :
    taxPaymentCompliance.expected a b c p = .established ↔
      (a = .negated ∨ b = .negated ∨ c = .negated) ∨ p = .established := by
  cases a <;> cases b <;> cases c <;> cases p <;>
    simp [taxPaymentCompliance, LawSource.SourceText.literalModel, LegalModel.literal,
      taxpayerStatus, FactStatus.and, FactStatus.not, FactStatus.or]

theorem taxPaymentCompliance_negated_iff (a b c p : FactStatus) :
    taxPaymentCompliance.expected a b c p = .negated ↔
      a = .established ∧ b = .established ∧ c = .established ∧ p = .negated := by
  cases a <;> cases b <;> cases c <;> cases p <;>
    simp [taxPaymentCompliance, LawSource.SourceText.literalModel, LegalModel.literal,
      taxpayerStatus, FactStatus.and, FactStatus.not, FactStatus.or]

/-- 第1条第1句纳税人定义规则切面。 -/
@[legal_model, legal_non_action] inductive Art1TaxpayerRule where
  | designatedTaxpayer
  deriving DecidableEq

@[legal_model] def art1TaxpayerRuleModel : LegalModel (List Art1TaxpayerRule) :=
  art1p1.literalModel
    "在中华人民共和国境内依照烟草专卖法规定收购烟叶的单位为烟叶税的纳税人。"
    "用于逐条原文—规则机器核验第1条第1句纳税人定义。"
    [.designatedTaxpayer]

@[legal_model] def art1TaxpayerRuleMapping : LegalModel.EnumerationMapping art1TaxpayerRuleModel :=
  art1TaxpayerRuleModel.mapSingleExplicit
    "在中华人民共和国境内，依照《中华人民共和国烟草专卖法》的规定收购烟叶的单位为烟叶税的纳税人"
    [.designatedTaxpayer]

@[norm_projection] def art1TaxpayerDefProjection :
    LegalModel.EnumerationProjection art1TaxpayerRuleModel :=
  art1TaxpayerRuleMapping.statement .composition
    "依照《中华人民共和国烟草专卖法》的规定收购烟叶的单位"
    (decode := art1TaxpayerRuleMapping.decodeWrapped
      "在中华人民共和国境内，依照《中华人民共和国烟草专卖法》的规定收购烟叶的单位")
    (prerequisites := ["在中华人民共和国境内", "依照《中华人民共和国烟草专卖法》的规定收购烟叶"])
    (paragraphRelations := [.composition, .duty])
    (variants := [(fun _ => "为其他税种的纳税人", none)])
    (wrongActors := ["个人", "税务机关"])

/-- 第1条第2句依法缴纳义务规则切面。 -/
@[legal_model, legal_non_action] inductive Art1PaymentDutyRule where
  | payTobaccoLeafTaxPerLaw
  deriving DecidableEq

@[legal_model] def art1PaymentDutyRuleModel : LegalModel (List Art1PaymentDutyRule) :=
  art1p1.literalModel
    "纳税人应当依照本法规定缴纳烟叶税。"
    "用于逐条原文—规则机器核验第1条第2句缴纳义务。"
    [.payTobaccoLeafTaxPerLaw]

@[legal_model] def art1PaymentDutyRuleMapping :
    LegalModel.EnumerationMapping art1PaymentDutyRuleModel :=
  art1PaymentDutyRuleModel.mapSingleExplicit "纳税人应当依照本法规定缴纳烟叶税"
    [.payTobaccoLeafTaxPerLaw]

@[norm_projection] def art1PaymentDutyProjection :
    LegalModel.EnumerationProjection art1PaymentDutyRuleModel :=
  art1PaymentDutyRuleMapping.statement .duty "纳税人"
    (decode := art1PaymentDutyRuleMapping.decodeWrapped "纳税人应当")
    (paragraphRelations := [.composition, .duty])
    (variants := [(fun _ => "免予缴纳烟叶税", none)])
    (wrongActors := ["税务机关", "烟草专卖行政主管部门"])

/-! ## 第3条：计税依据（实际支付的价款总额） -/

/-- 计税依据汇总（第3条）：将纳税人收购烟叶实际支付的各项价款（以分计）精确累加为价款总额。 -/
@[legal_model] def taxBaseTotal : LegalModel (List Nat → Nat) :=
  art3p1.literalModel
    "烟叶税的计税依据为纳税人收购烟叶实际支付的价款总额。"
    "收购价款与价外补贴等各明细项的法律归属由外部事实核定；本模型以分为单位精确汇总。"
    (fun payments => payments.foldl (· + ·) 0)
    (externalFacts := ["纳税人收购烟叶实际支付的各项价款（分）"])

@[legal_auxiliary "列表求和累加器平移引理，支撑第3条计税依据汇总定理"] private theorem foldl_add_acc (acc : Nat) (xs : List Nat) :
    xs.foldl (· + ·) acc = acc + xs.foldl (· + ·) 0 := by
  induction xs generalizing acc with
  | nil => simp
  | cons x tl ih =>
    simp only [List.foldl]
    rw [ih (acc + x), ih (0 + x)]
    omega

theorem taxBaseTotal_nil : taxBaseTotal.expected [] = 0 := rfl

theorem taxBaseTotal_cons (x : Nat) (xs : List Nat) :
    taxBaseTotal.expected (x :: xs) = x + taxBaseTotal.expected xs := by
  simp only [taxBaseTotal, LawSource.SourceText.literalModel, LegalModel.literal, List.foldl]
  rw [foldl_add_acc (0 + x) xs]
  omega

theorem taxBaseTotal_append (xs ys : List Nat) :
    taxBaseTotal.expected (xs ++ ys) =
      taxBaseTotal.expected xs + taxBaseTotal.expected ys := by
  induction xs with
  | nil => simp [taxBaseTotal_nil]
  | cons x tl ih =>
    simp only [List.cons_append, taxBaseTotal_cons, ih]
    omega

/-- 第3条计税依据规则切面。 -/
@[legal_model, legal_non_action] inductive Art3TaxBaseRule where
  | actualTotalPricePaid
  deriving DecidableEq

@[legal_model] def art3TaxBaseRuleModel : LegalModel (List Art3TaxBaseRule) :=
  art3p1.literalModel
    "烟叶税的计税依据为纳税人收购烟叶实际支付的价款总额。"
    "用于逐条原文—规则机器核验第3条计税依据。"
    [.actualTotalPricePaid]

@[legal_model] def art3TaxBaseRuleMapping :
    LegalModel.EnumerationMapping art3TaxBaseRuleModel :=
  art3TaxBaseRuleModel.mapSingleExplicit
    "烟叶税的计税依据为纳税人收购烟叶实际支付的价款总额"
    [.actualTotalPricePaid]

@[norm_projection] def art3TaxBaseProjection :
    LegalModel.EnumerationProjection art3TaxBaseRuleModel :=
  art3TaxBaseRuleMapping.statement .composition "纳税人"
    (decode := art3TaxBaseRuleMapping.decodeExact
      "烟叶税的计税依据为收购烟叶实际支付的价款总额"
      "烟叶税的计税依据为纳税人收购烟叶实际支付的价款总额")
    (territorialScope := some "烟叶税")
    (variants := [(fun _ => "烟叶税的计税依据为核定最低收购价", none)])
    (wrongActors := ["税务机关"])

/-! ## 第4条：法定税率（百分之二十） -/

/-- 法定税率核对（第4条）：对任意有理数形式税率 `num / den` 核对是否等于百分之二十；
分母为零属非法输入，失败关闭返回 `undetermined`。 -/
@[legal_model] def rateMatchesStatutory : LegalModel (Nat → Nat → FactStatus) :=
  art4p1.literalModel
    "烟叶税的税率固定为百分之二十，无幅度区间；分母为零的非法比率保持待核。"
    "以交叉相乘精确检验任意正分母有理数是否等于 20/100，杜绝浮点误差。"
    (fun num den =>
      if den = 0 then .undetermined
      else if num * 100 = 20 * den then .established
      else .negated)
    (externalFacts := ["适用税率分子", "适用税率分母"])

theorem rateMatchesStatutory_zero_den (num : Nat) :
    rateMatchesStatutory.expected num 0 = .undetermined := by
  simp [rateMatchesStatutory, LawSource.SourceText.literalModel, LegalModel.literal]

theorem rateMatchesStatutory_established_iff (num den : Nat) :
    rateMatchesStatutory.expected num den = .established ↔
      0 < den ∧ num * 100 = 20 * den := by
  unfold rateMatchesStatutory LawSource.SourceText.literalModel LegalModel.literal
  by_cases h0 : den = 0
  · subst h0; simp
  · by_cases heq : num * 100 = 20 * den
    · simp [h0, heq]; omega
    · simp [h0, heq]

theorem rateMatchesStatutory_negated_iff (num den : Nat) :
    rateMatchesStatutory.expected num den = .negated ↔
      0 < den ∧ num * 100 ≠ 20 * den := by
  unfold rateMatchesStatutory LawSource.SourceText.literalModel LegalModel.literal
  by_cases h0 : den = 0
  · subst h0; simp
  · by_cases heq : num * 100 = 20 * den
    · simp [h0, heq]
    · simp [h0, heq]; omega

/-- 第4条固定税率规则切面。 -/
@[legal_model, legal_non_action] inductive Art4TaxRateRule where
  | twentyPercentRate
  deriving DecidableEq

@[legal_model] def art4TaxRateRuleModel : LegalModel (List Art4TaxRateRule) :=
  art4p1.literalModel
    "烟叶税的税率为百分之二十。"
    "用于逐条原文—规则机器核验第4条固定税率。"
    [.twentyPercentRate]

@[legal_model] def art4TaxRateRuleMapping :
    LegalModel.EnumerationMapping art4TaxRateRuleModel :=
  art4TaxRateRuleModel.mapSingleExplicit "烟叶税的税率为百分之二十" [.twentyPercentRate]

@[norm_projection] def art4TaxRateProjection :
    LegalModel.EnumerationProjection art4TaxRateRuleModel :=
  art4TaxRateRuleMapping.statement .composition "烟叶税"
    (decode := art4TaxRateRuleMapping.decodeWrapped "烟叶税的")
    (quantityConstraint := some "百分之二十")
    (variants := [(fun _ => "税率为百分之十", none)])
    (wrongActors := ["纳税人", "税务机关"])

/-! ## 第5条：应纳税额计算 -/

/-- 应纳税额分子（第3至5条）：计税依据为收购烟叶实际支付的价款总额，
税率百分之二十，应纳税额为价款总额乘以税率。价款以分计，本函数返回
以百分之一分为单位的精确分子 `priceFen * 20`，实际税额为该值除以 100
分，不作舍入。 -/
@[legal_model] def taxDueNumerator : LegalModel (Nat → Nat) :=
  ⟨{ source := art5p1
     supporting :=
       [⟨art3p1, .relatedProvision, "计税依据是实际支付的价款总额。"⟩,
        ⟨art4p1, .relatedProvision, "税率固定为百分之二十，无幅度。"⟩]
     methods := [.literal]
     conclusion := "应纳税额恒为实际支付价款总额的百分之二十，以百分之一分为单位精确计分子。"
     scopeNote := "价款总额构成与申报舍入的配套口径另核；本模型不作舍入。"
     externalFacts := ["收购烟叶实际支付的价款总额（分）"] },
   fun priceFen => priceFen * 20⟩

theorem taxDue_zero : taxDueNumerator.expected 0 = 0 := rfl

theorem taxDue_twenty_percent (p : Nat) :
    taxDueNumerator.expected p * 5 = p * 100 ∧
      taxDueNumerator.expected p = p * 20 := by
  constructor <;> simp [taxDueNumerator] <;> omega

theorem taxDue_mono (p q : Nat) (h : p ≤ q) :
    taxDueNumerator.expected p ≤ taxDueNumerator.expected q := by
  simp only [taxDueNumerator]
  exact Nat.mul_le_mul_right 20 h

theorem taxDue_additive (p q : Nat) :
    taxDueNumerator.expected (p + q) =
      taxDueNumerator.expected p + taxDueNumerator.expected q := by
  simp only [taxDueNumerator]
  omega

/-- 第5条应纳税额计算公式规则切面。 -/
@[legal_model, legal_non_action] inductive Art5TaxCalcRule where
  | totalPriceTimesRate
  deriving DecidableEq

@[legal_model] def art5TaxCalcRuleModel : LegalModel (List Art5TaxCalcRule) :=
  art5p1.literalModel
    "烟叶税的应纳税额按照纳税人收购烟叶实际支付的价款总额乘以税率计算。"
    "用于逐条原文—规则机器核验第5条计税公式。"
    [.totalPriceTimesRate]

@[legal_model] def art5TaxCalcRuleMapping :
    LegalModel.EnumerationMapping art5TaxCalcRuleModel :=
  art5TaxCalcRuleModel.mapSingleExplicit
    "烟叶税的应纳税额按照纳税人收购烟叶实际支付的价款总额乘以税率计算"
    [.totalPriceTimesRate]

@[norm_projection] def art5TaxCalcProjection :
    LegalModel.EnumerationProjection art5TaxCalcRuleModel :=
  art5TaxCalcRuleMapping.statement .composition "纳税人"
    (decode := art5TaxCalcRuleMapping.decodeExact
      "烟叶税应纳税额按收购烟叶实际支付的价款总额乘以税率计算"
      "烟叶税的应纳税额按照纳税人收购烟叶实际支付的价款总额乘以税率计算")
    (territorialScope := some "烟叶税")
    (quantityConstraint := some "价款总额×税率")
    (variants := [(fun _ => "烟叶税应纳税额按收购数量定额计算", none)])
    (wrongActors := ["税务机关"])

/-! ## 第6条：征收管理机关与法律依据 -/

/-- 征收管理合法性三态门控（第6条）：由税务机关实施、依照本法有关规定、
依照《中华人民共和国税收征收管理法》有关规定，三要件以强克莱尼合取组合。 -/
@[legal_model] def administrationLawful :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus) :=
  art6p1.literalModel
    "烟叶税征收管理须由税务机关依照本法和《中华人民共和国税收征收管理法》的有关规定实施。"
    "具体征管程序规范由税收征收管理法及其实施细则另行规定；本模型刻画主体与双法依据的三要件合取。"
    (fun isTaxAuthority followsTobaccoTaxLaw followsTaxCollectionLaw =>
      (isTaxAuthority.and followsTobaccoTaxLaw).and followsTaxCollectionLaw)
    (externalFacts := ["实施征管的主体是否为税务机关", "是否依照烟叶税法有关规定", "是否依照税收征收管理法有关规定"])

theorem administrationLawful_established_iff (a b c : FactStatus) :
    administrationLawful.expected a b c = .established ↔
      a = .established ∧ b = .established ∧ c = .established := by
  cases a <;> cases b <;> cases c <;>
    simp [administrationLawful, LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.and]

theorem administrationLawful_negated_iff (a b c : FactStatus) :
    administrationLawful.expected a b c = .negated ↔
      a = .negated ∨ b = .negated ∨ c = .negated := by
  cases a <;> cases b <;> cases c <;>
    simp [administrationLawful, LawSource.SourceText.literalModel, LegalModel.literal, FactStatus.and]

/-- 第6条征收管理职权规则切面。 -/
@[legal_model, legal_non_action] inductive Art6AdministrationRule where
  | administerByTaxAuthority
  deriving DecidableEq

@[legal_model] def art6AdministrationRuleModel : LegalModel (List Art6AdministrationRule) :=
  art6p1.literalModel
    "烟叶税由税务机关依照本法和《中华人民共和国税收征收管理法》的有关规定征收管理。"
    "用于逐条原文—规则机器核验第6条征收管理职权。"
    [.administerByTaxAuthority]

@[legal_model] def art6AdministrationRuleMapping :
    LegalModel.EnumerationMapping art6AdministrationRuleModel :=
  art6AdministrationRuleModel.mapSingleExplicit
    "烟叶税由税务机关依照本法和《中华人民共和国税收征收管理法》的有关规定征收管理"
    [.administerByTaxAuthority]

@[norm_projection] def art6AdministrationProjection :
    LegalModel.EnumerationProjection art6AdministrationRuleModel :=
  art6AdministrationRuleMapping.statement .authority "税务机关"
    (decode := art6AdministrationRuleMapping.decodeStripped
      (dropSuf := "烟叶税") (rePre := "烟叶税由税务机关"))
    (variants := [(fun _ => "依照地方规定征收管理烟叶税", none)])
    (wrongActors := ["纳税人", "烟草专卖行政主管部门"])

/-! ## 第7条：申报缴纳管辖 -/

/-- 申报缴纳管辖（第6、7条）：烟叶税由税务机关征收管理，纳税人向
烟叶收购地的主管税务机关申报缴纳。收购地到主管税务机关的对应关系
由外部配置映射 `authorityOf` 给定——条文只确定“向收购地的主管机关
申报缴纳”，并不保证不同收购地对应不同机关，多个收购地可以同属一个
主管机关，故不把收购地标识本身当作机关标识、也不主张单射性。
收购地标识为空、或外部映射给出的机关标识为空，均属非法输入，
返回 `none`。 -/
@[legal_model] def competentAuthority :
    LegalModel ((String → String) → String → Option String) :=
  ⟨{ source := art7p1
     supporting :=
       [⟨art6p1, .relatedProvision, "征收管理机关为税务机关，程序适用税收征收管理法。"⟩]
     methods := [.literal]
     conclusion := "申报缴纳的主管税务机关是外部配置映射为已确定的烟叶收购地所配置的机关；收购地未确定或未配置机关时无从确定主管机关。条文不保证不同收购地对应不同机关。"
     scopeNote := "收购地到主管税务机关的对应关系由外部配置给定，本模型不预设其单射性；收购地与机关标识须由调用方规范化填写，跨地区收购的分别申报口径另核。"
     externalFacts := ["烟叶收购地", "收购地到主管税务机关的外部配置映射"] },
   fun authorityOf acquisitionPlace =>
     if acquisitionPlace = "" ∨ authorityOf acquisitionPlace = "" then none
     else some (authorityOf acquisitionPlace)⟩

theorem competentAuthority_of_place (authorityOf : String → String)
    (s : String) (hs : s ≠ "") (ha : authorityOf s ≠ "") :
    competentAuthority.expected authorityOf s = some (authorityOf s) := by
  simp [competentAuthority, hs, ha]

theorem competentAuthority_empty_none (authorityOf : String → String) :
    competentAuthority.expected authorityOf "" = none := rfl

theorem competentAuthority_none_iff (authorityOf : String → String)
    (s : String) :
    competentAuthority.expected authorityOf s = none ↔
      s = "" ∨ authorityOf s = "" := by
  by_cases hs : s = ""
  · simp [competentAuthority, hs]
  · by_cases ha : authorityOf s = ""
    · simp [competentAuthority, hs, ha]
    · simp [competentAuthority, hs, ha]

/-- 第7条不蕴含单射性：同一外部配置可以把两个不同收购地配置到
同一个主管税务机关，两地解析结果相同而收购地不同。 -/
theorem competentAuthority_same_authority_allowed :
    ∃ (authorityOf : String → String) (s t : String),
      s ≠ t ∧ s ≠ "" ∧ t ≠ "" ∧
        competentAuthority.expected authorityOf s =
          competentAuthority.expected authorityOf t ∧
        competentAuthority.expected authorityOf s = some "authority" := by
  refine ⟨fun _ => "authority", "place-a", "place-b", by decide, by decide,
    by decide, rfl, rfl⟩

/-- 第7条申报缴纳管辖义务规则切面。 -/
@[legal_model, legal_non_action] inductive Art7FilingDutyRule where
  | fileAndPayAtAcquisitionAuthority
  deriving DecidableEq

@[legal_model] def art7FilingDutyRuleModel : LegalModel (List Art7FilingDutyRule) :=
  art7p1.literalModel
    "纳税人应当向烟叶收购地的主管税务机关申报缴纳烟叶税。"
    "用于逐条原文—规则机器核验第7条申报缴纳地点义务。"
    [.fileAndPayAtAcquisitionAuthority]

@[legal_model] def art7FilingDutyRuleMapping :
    LegalModel.EnumerationMapping art7FilingDutyRuleModel :=
  art7FilingDutyRuleModel.mapSingleExplicit
    "纳税人应当向烟叶收购地的主管税务机关申报缴纳烟叶税"
    [.fileAndPayAtAcquisitionAuthority]

@[norm_projection] def art7FilingJurisdictionProjection :
    LegalModel.EnumerationProjection art7FilingDutyRuleModel :=
  art7FilingDutyRuleMapping.statement .duty "纳税人"
    (decode := art7FilingDutyRuleMapping.decodeWrapped "纳税人应当")
    (variants := [(fun _ => "向纳税人机构所在地的主管税务机关申报缴纳烟叶税", none)])
    (wrongActors := ["税务机关"])

/-! ## 第8条：纳税义务发生时间 -/

/-- 纳税义务发生时间（第8条）：收购烟叶的当日。模型以收购日序号为
输入，义务发生日恒等于收购日，且不早于收购日、不晚于收购日。 -/
@[legal_model] def obligationDay : LegalModel (Nat → Nat) :=
  ⟨{ source := art8p1
     methods := [.literal]
     conclusion := "纳税义务在收购烟叶当日发生，无提前或递延。"
     scopeNote := "收购日的认定（交付、付款时点）由外部事实核定。"
     externalFacts := ["收购烟叶的日期"] },
   fun acquisitionDay => acquisitionDay⟩

theorem obligationDay_eq_acquisition (d : Nat) :
    obligationDay.expected d = d ∧
      ¬ obligationDay.expected d < d ∧ ¬ d < obligationDay.expected d := by
  simp [obligationDay]

/-- 第8条纳税义务发生时间规则切面。 -/
@[legal_model, legal_non_action] inductive Art8ObligationTimeRule where
  | dayOfAcquisition
  deriving DecidableEq

@[legal_model] def art8ObligationTimeRuleModel : LegalModel (List Art8ObligationTimeRule) :=
  art8p1.literalModel
    "烟叶税的纳税义务发生时间为纳税人收购烟叶的当日。"
    "用于逐条原文—规则机器核验第8条纳税义务发生时间。"
    [.dayOfAcquisition]

@[legal_model] def art8ObligationTimeRuleMapping :
    LegalModel.EnumerationMapping art8ObligationTimeRuleModel :=
  art8ObligationTimeRuleModel.mapSingleExplicit
    "烟叶税的纳税义务发生时间为纳税人收购烟叶的当日"
    [.dayOfAcquisition]

@[norm_projection] def art8ObligationTimeProjection :
    LegalModel.EnumerationProjection art8ObligationTimeRuleModel :=
  art8ObligationTimeRuleMapping.statement .composition "纳税人"
    (decode := art8ObligationTimeRuleMapping.decodeExact
      "烟叶税的纳税义务发生时间为收购烟叶的当日"
      "烟叶税的纳税义务发生时间为纳税人收购烟叶的当日")
    (proceduralTiming := some "收购烟叶的当日")
    (variants := [(fun _ => "烟叶税的纳税义务发生时间为次月一日", none)])
    (wrongActors := ["税务机关"])

/-! ## 第9条：按月计征与十五日申报缴纳期限 -/

/-- 取某合法公历日期所属月份的月末公历日期。 -/
@[legal_auxiliary "公历月末辅助计算，服务第9条按月计征终了日定位"]
def monthEndYmd (d : Ymd) : Ymd :=
  { year := d.year, month := d.month, day := daysInMonth d.year d.month }

/-- 按月计征与十五日申报缴纳期限判定（第9条）：
任一日期非法时失败关闭返回 `none`；全部合法时，申报日与缴税日均须落在
纳税义务发生月终了之日起十五日内（含端点）。法定节假日顺延由税收征管配套规则另核。 -/
@[legal_model] def monthlyFilingTimely : LegalModel (Ymd → Ymd → Ymd → Option Bool) :=
  art9p1.literalModel
    "烟叶税按月计征，纳税人须于纳税义务发生月终了之日起十五日内同时完成申报与缴纳税款。"
    "法定节假日顺延由《税收征收管理法实施细则》及节假日日历另核；既有覆盖分片已由 StatutoryPeriods.Fiscal 登记第9条，本模型采用通用 Ymd 日历类型补齐逐条对照。"
    (fun liabilityDate filedDate paidDate =>
      if !liabilityDate.valid || !filedDate.valid || !paidDate.valid then none
      else
        let anchor := (monthEndYmd liabilityDate).toOrdinal
        let f := filedDate.toOrdinal
        let p := paidDate.toOrdinal
        some (decide (anchor ≤ f ∧ f ≤ anchor + 15 ∧ anchor ≤ p ∧ p ≤ anchor + 15)))
    (externalFacts := ["纳税义务发生日（Ymd）", "申报日（Ymd）", "缴税日（Ymd）"])

theorem monthlyFilingTimely_invalid_none (l f p : Ymd)
    (h : l.valid = false ∨ f.valid = false ∨ p.valid = false) :
    monthlyFilingTimely.expected l f p = none := by
  unfold monthlyFilingTimely LawSource.SourceText.literalModel LegalModel.literal
  rcases h with h | h | h <;> simp [h]

theorem monthlyFilingTimely_some_true_iff (l f p : Ymd) :
    monthlyFilingTimely.expected l f p = some true ↔
      l.valid = true ∧ f.valid = true ∧ p.valid = true ∧
      (monthEndYmd l).toOrdinal ≤ f.toOrdinal ∧ f.toOrdinal ≤ (monthEndYmd l).toOrdinal + 15 ∧
      (monthEndYmd l).toOrdinal ≤ p.toOrdinal ∧ p.toOrdinal ≤ (monthEndYmd l).toOrdinal + 15 := by
  unfold monthlyFilingTimely LawSource.SourceText.literalModel LegalModel.literal
  by_cases hl : l.valid = true
  · by_cases hf : f.valid = true
    · by_cases hp : p.valid = true
      · simp [hl, hf, hp]
      · simp [hl, hf, hp]
    · simp [hl, hf]
  · simp [hl]

theorem monthlyFilingTimely_same_month_eq (l1 l2 f p : Ymd)
    (h1 : l1.valid = true) (h2 : l2.valid = true)
    (hy : l1.year = l2.year) (hm : l1.month = l2.month) :
    monthlyFilingTimely.expected l1 f p = monthlyFilingTimely.expected l2 f p := by
  simp only [monthlyFilingTimely, LawSource.SourceText.literalModel, LegalModel.literal,
    h1, h2, monthEndYmd, hy, hm]; rfl

/-- 第9条申报并缴纳税款程序规则切面。 -/
@[legal_model, legal_non_action] inductive Art9FilingProcedureRule where
  | fileAndPayTax
  deriving DecidableEq

@[legal_model] def art9FilingProcedureRuleModel : LegalModel (List Art9FilingProcedureRule) :=
  art9p1.literalModel
    "烟叶税按月计征，纳税人应当于纳税义务发生月终了之日起十五日内申报并缴纳税款。"
    "用于逐条原文—规则机器核验第9条按月计征与十五日申报缴纳程序。"
    [.fileAndPayTax]

@[legal_model] def art9FilingProcedureRuleMapping :
    LegalModel.EnumerationMapping art9FilingProcedureRuleModel :=
  art9FilingProcedureRuleModel.mapSingleExplicit
    "烟叶税按月计征，纳税人应当于纳税义务发生月终了之日起十五日内申报并缴纳税款"
    [.fileAndPayTax]

@[norm_projection] def art9FilingPeriodProjection :
    LegalModel.EnumerationProjection art9FilingProcedureRuleModel :=
  art9FilingProcedureRuleMapping.statement .procedure "纳税人"
    (decode := art9FilingProcedureRuleMapping.decodeWrapped
      "烟叶税按月计征，纳税人应当于纳税义务发生月终了之日起十五日内")
    (prerequisites := ["烟叶税按月计征"])
    (proceduralTiming := some "纳税义务发生月终了之日起十五日内")
    (quantityConstraint := some "十五日")
    (variants := [(fun _ => "仅申报不缴纳税款", none)])
    (wrongActors := ["税务机关"])

/-! ## 第10条：施行日期与旧条例同时废止 -/

/-- 法定施行日：2018-07-01（第10条）。 -/
@[legal_auxiliary "第10条法定施行日公历常量 2018-07-01"]
def effectiveDate : Ymd := { year := 2018, month := 7, day := 1 }

/-- 第10条施行与旧条例同时废止阶段。 -/
@[legal_auxiliary "第10条施行日划分结果枚举（非原文明列词表）"] inductive Art10EffectivePhase where
  | preCommencement
  | inForceAndRepealed
  deriving DecidableEq

/-- 施行与同时废止判定（第10条）：非法公历日期失败关闭返回 `none`；
2018-07-01 当日及之后本法施行且 2006-04-28 暂行条例同时废止，此前尚未触发本条生效与废止。 -/
@[legal_model] def lawEffectivePhase : LegalModel (Ymd → Option Art10EffectivePhase) :=
  art10p1.literalModel
    "本法自2018年7月1日起施行，同时废止2006年4月28日国务院公布的《中华人民共和国烟叶税暂行条例》；非法日期失败关闭。"
    "本模型刻画2018-07-01前后本法施行与旧条例同时废止的切换边界，不对2006-04-28之前的历史制度作外推。"
    (fun d =>
      if !d.valid then none
      else if effectiveDate.le d then some .inForceAndRepealed
      else some .preCommencement)
    (externalFacts := ["评估公历日期（Ymd）"])

theorem lawEffectivePhase_invalid_none (d : Ymd) (h : d.valid = false) :
    lawEffectivePhase.expected d = none := by
  simp [lawEffectivePhase, LawSource.SourceText.literalModel, LegalModel.literal, h]

theorem lawEffectivePhase_inForce_iff (d : Ymd) :
    lawEffectivePhase.expected d = some .inForceAndRepealed ↔
      d.valid = true ∧ effectiveDate.le d = true := by
  unfold lawEffectivePhase LawSource.SourceText.literalModel LegalModel.literal
  by_cases hv : d.valid = true
  · by_cases hle : effectiveDate.le d = true
    · simp [hv, hle]
    · simp [hv, hle]
  · simp [hv]

theorem lawEffectivePhase_preCommencement_iff (d : Ymd) :
    lawEffectivePhase.expected d = some .preCommencement ↔
      d.valid = true ∧ effectiveDate.le d = false := by
  unfold lawEffectivePhase LawSource.SourceText.literalModel LegalModel.literal
  by_cases hv : d.valid = true
  · by_cases hle : effectiveDate.le d = true
    · simp [hv, hle]
    · simp [hv, hle]
  · simp [hv]

theorem lawEffectivePhase_cutoff_boundary :
    lawEffectivePhase.expected { year := 2018, month := 6, day := 30 } = some .preCommencement ∧
      lawEffectivePhase.expected { year := 2018, month := 7, day := 1 } = some .inForceAndRepealed := by
  decide

/-- 第10条施行与同时废止双分句枚举。 -/
@[legal_model, legal_non_action] inductive Art10EffectClause where
  | commencement2018
  | repeal2006Regulations
  deriving DecidableEq

@[legal_model] def art10EffectModel : LegalModel (List Art10EffectClause) :=
  art10p1.literalModel
    "本法自2018年7月1日起施行，同时废止2006年4月28日国务院公布的《中华人民共和国烟叶税暂行条例》。"
    "用于逐条原文—规则机器核验第10条施行与旧条例废止双效力。"
    [.commencement2018, .repeal2006Regulations]

@[legal_model] def art10EffectMapping : LegalModel.EnumerationMapping art10EffectModel :=
  art10EffectModel.mapAtoms
    [("本法自2018年7月1日起施行", .commencement2018),
     ("2006年4月28日国务院公布的《中华人民共和国烟叶税暂行条例》同时废止", .repeal2006Regulations)]

@[norm_projection] def art10EffectProjection :
    LegalModel.EnumerationProjection art10EffectModel :=
  art10EffectMapping.statement .effect "本法"
    (decode := art10EffectMapping.decodeWrappedParts "，同时废止" [("本法", ""), ("", "同时废止")])
    (proceduralTiming := some "2018年7月1日")
    (variants :=
      [(fun _ => "自2018年7月1日起施行", none),
       (fun _ => "自2019年7月1日起施行，同时废止2006年4月28日国务院公布的《中华人民共和国烟叶税暂行条例》", none)])
    (wrongActors := ["国务院", "税务机关"])

/-! ## 回归断言 -/

example : leafKinds.expected = [.flueCured, .airSunCured] := rfl
example : taxpayerStatus.expected .established .established .established
    = .established := rfl
example : taxpayerStatus.expected .established .undetermined .established
    = .undetermined := rfl
example : taxpayerStatus.expected .established .established .negated
    = .negated := rfl
example : taxPaymentCompliance.expected .established .established .established .negated
    = .negated := rfl
example : taxBaseTotal.expected [10000, 1000] = 11000 := rfl
example : rateMatchesStatutory.expected 1 5 = .established := rfl
example : rateMatchesStatutory.expected 20 0 = .undetermined := rfl
example : taxDueNumerator.expected 10000 = 200000 := rfl
example : taxDueNumerator.expected 1 = 20 := rfl
example : administrationLawful.expected .established .established .established
    = .established := rfl
example : competentAuthority.expected (fun _ => "authority")
    "acquisition-place" = some "authority" := rfl
example : competentAuthority.expected (fun _ => "") "acquisition-place"
    = none := rfl
example : obligationDay.expected 5 = 5 := rfl
example : monthlyFilingTimely.expected ⟨2024, 2, 29⟩ ⟨2024, 3, 15⟩ ⟨2024, 3, 15⟩
    = some true := by decide
example : monthlyFilingTimely.expected ⟨2024, 2, 29⟩ ⟨2024, 3, 15⟩ ⟨2024, 3, 16⟩
    = some false := by decide

/-! ## 第3至5条：部分价款待核时，给定的精确税额能否成立 -/

@[legal_auxiliary "按位置保留或略去列表元素，等值元素仍可分别选择"]
private def selections : List Nat → List (List Nat)
  | [] => [[]]
  | x :: xs =>
    let rest := selections xs
    rest ++ rest.map (x :: ·)

@[legal_auxiliary "枚举恰好覆盖全部子列表"]
private theorem selections_spec (xs ys : List Nat) :
    ys ∈ selections xs ↔ List.Sublist ys xs := by
  induction xs generalizing ys with
  | nil => simp [selections]
  | cons x xs ih =>
    simp only [selections, List.mem_append, List.mem_map, ih]
    constructor
    · rintro (h | ⟨zs, h, rfl⟩)
      · exact h.cons x
      · exact h.cons_cons x
    · intro h
      cases h with
      | cons _ h => exact .inl h
      | cons_cons _ h => exact .inr ⟨_, h, rfl⟩

theorem taxBaseTotal_eq_sum (xs : List Nat) :
    taxBaseTotal.expected xs = xs.sum := by
  induction xs with
  | nil => rfl
  | cons x xs ih => rw [taxBaseTotal_cons, ih, List.sum_cons]

/-- 已确认计入的价款固定。每笔待核明细可独立整笔取舍，已排除的明细不输入。
仅核对候选税额是否吻合，不据此认定某笔明细应否计入。 -/
@[legal_model] def taxAmountMatch : LegalModel (List Nat → List Nat → Nat → FactStatus) :=
  ⟨{ source := art5p1
     supporting :=
       [⟨art3p1, .relatedProvision, "每种事实组合均按实际支付价款总额计税。"⟩,
        ⟨art4p1, .relatedProvision, "所有组合适用同一百分之二十税率。"⟩]
     methods := [.literal]
     conclusion := "所有组合税额均吻合时确认，全部不符时否定，只有部分吻合时待核。"
     scopeNote := "同一纳税人同一计税范围，待核项限可独立取舍的整笔金额，价款构成及补贴另核。未作申报舍入。"
     externalFacts := ["确认计入的价款明细（分）", "待核明细（分）", "候选税额（百分之一分）"] },
   fun fixed pending amount =>
     let base := taxBaseTotal.expected fixed
     let matchesAmount := fun ys =>
       decide (taxDueNumerator.expected (base + taxBaseTotal.expected ys) = amount)
     let choices := selections pending
     if choices.all matchesAmount then .established
     else if choices.any matchesAmount then .undetermined
     else .negated⟩

theorem taxAmountMatch_established_iff (fixed pending : List Nat) (amount : Nat) :
    taxAmountMatch.expected fixed pending amount = .established ↔
      ∀ ys, List.Sublist ys pending → (fixed.sum + ys.sum) * 20 = amount := by
  unfold taxAmountMatch
  dsimp only
  split <;> rename_i h
  all_goals simp only [List.all_eq_true, decide_eq_true_eq, selections_spec, taxBaseTotal_eq_sum,
    taxDueNumerator] at h
  · exact iff_of_true rfl h
  · split <;> exact iff_of_false (by decide) h

theorem taxAmountMatch_negated_iff (fixed pending : List Nat) (amount : Nat) :
    taxAmountMatch.expected fixed pending amount = .negated ↔
      ∀ ys, List.Sublist ys pending → (fixed.sum + ys.sum) * 20 ≠ amount := by
  unfold taxAmountMatch
  dsimp only
  split <;> rename_i h
  · simp only [List.all_eq_true, decide_eq_true_eq, selections_spec, taxBaseTotal_eq_sum,
      taxDueNumerator] at h
    exact iff_of_false (by decide) (fun hn => hn [] (List.nil_sublist _) (h [] (List.nil_sublist _)))
  · split <;> rename_i ha
    all_goals simp only [List.any_eq_true, decide_eq_true_eq, selections_spec, taxBaseTotal_eq_sum,
      taxDueNumerator] at ha
    · obtain ⟨ys, hy, he⟩ := ha
      exact iff_of_false (by decide) (fun hn => hn ys hy he)
    · exact iff_of_true rfl (fun ys hy he => ha ⟨ys, hy, he⟩)

theorem taxAmountMatch_undetermined_iff (fixed pending : List Nat) (amount : Nat) :
    taxAmountMatch.expected fixed pending amount = .undetermined ↔
      (∃ ys, List.Sublist ys pending ∧ (fixed.sum + ys.sum) * 20 = amount) ∧
      (∃ zs, List.Sublist zs pending ∧ (fixed.sum + zs.sum) * 20 ≠ amount) := by
  have a := taxAmountMatch_established_iff fixed pending amount
  have n := taxAmountMatch_negated_iff fixed pending amount
  have mixed : ∀ s : FactStatus, s = .undetermined ↔ s ≠ .negated ∧ s ≠ .established := by
    intro s
    cases s <;> decide
  rw [mixed, Ne, Ne, n, a]
  simp

/-- 任一正额待核明细使全不计与全计的结果严格分离。 -/
theorem taxAmountMatch_endpoints (fixed pending : List Nat) (hp : 0 < pending.sum) :
    taxAmountMatch.expected fixed pending (fixed.sum * 20) = .undetermined ∧
    taxAmountMatch.expected fixed pending ((fixed.sum + pending.sum) * 20) = .undetermined := by
  rw [taxAmountMatch_undetermined_iff, taxAmountMatch_undetermined_iff]
  have empty := List.nil_sublist pending
  have full := List.Sublist.refl pending
  have gap : (fixed.sum + pending.sum) * 20 ≠ fixed.sum * 20 := by omega
  exact ⟨⟨⟨[], empty, by simp⟩, ⟨pending, full, gap⟩⟩,
    ⟨⟨pending, full, rfl⟩, ⟨[], empty, by simpa using Ne.symm gap⟩⟩⟩

example : taxAmountMatch.expected [1001] [0] 20020 = .established := by decide
example : taxAmountMatch.expected [1001] [2, 5] 20060 = .undetermined := by decide
example : taxAmountMatch.expected [1001] [2, 5] 20080 = .negated := by decide
example : taxAmountMatch.expected [1001] [2, 2] 20100 = .undetermined := by decide
example : taxAmountMatch.expected [1001] [] 20000 = .negated := by decide

end CnLaw.Semantics.TobaccoLeafTax
