import CnLaw.Semantics.Economic.Taxation.StampTaxSchedules
import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国印花税法》第1条、第8条、第9条、第10条、第11条 ·
纳税人两类、应纳税额、多税目分别计算与从高、多方分别计算、
营业账簿增加部分

2021-06-10 通过，2022-07-01 施行（第20条）。原文逐字核对仓库固定
镜像的逐条规范层（CnLawNational.N.Economic.S063）。

本专题只核：境内书立应税凭证、进行证券交易者与境外书立在境内
使用应税凭证者两类纳税人；应纳税额按照计税依据乘以适用税率
计算；同一应税凭证载有两个以上税目事项时分别列明金额的分别
计算、未分别列明的从高适用税率，且从高结果不低于分别计算结果；
同一应税凭证由两方以上当事人书立的按照各自涉及的金额分别计算；
已缴纳印花税的营业账簿以后年度合计金额增加的按照增加部分计算。
第3条证券交易出让方已有既有登记，第6、7、12、13、14条已有既有
模块，本专题不重证；附表各税目具体税率数值不在本专题内，适用
税率作为外部核定参数输入。末节逐方计算采用分与十万分率，其他金额与税率用精确有理数；负金额、负
税率等非法输入不产生金额。条文只在前提成立时给出结论的，前提
被否定或者未定时保留未定，不编码为结论否定；纳税人两类为第1条
穷尽列举，两类均被否定时纳税人地位被否定。
-/

namespace CnLaw.Semantics.Economic.StampDuty.TaxpayerAndCalculation
open CnLaw CnLaw.Organization CnLaw.LawSource CnLaw.LegalModel

/-- 纳税人两类（第1条）：在境内书立应税凭证、进行证券交易的单位
和个人为纳税人；在境外书立在境内使用的应税凭证的单位和个人
应当缴纳印花税。两类为本条穷尽列举，任一类成立即为纳税人，
一类成立时另一类未定不影响结论，两类均被否定时地位被否定，
其余组合保留未定。 -/
@[legal_model] def taxpayerStatus :
    LegalModel (FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := SourceText.inEdition ⟨"cn_05_063", "2021-06-10"⟩ (.ordinary 1) "1"
        "在中华人民共和国境内书立应税凭证、进行证券交易的单位和个人，为印花税的纳税人，应当依照本法规定缴纳印花税。"
     supporting :=
       [⟨SourceText.inEdition ⟨"cn_05_063", "2021-06-10"⟩ (.ordinary 1) "2"
          "在中华人民共和国境外书立在境内使用的应税凭证的单位和个人，应当依照本法规定缴纳印花税。",
         .relatedProvision, "境外书立在境内使用的应税凭证者亦应缴纳。"⟩]
     methods := [.literal]
     conclusion := "境内书立应税凭证、进行证券交易者与境外书立在境内使用应税凭证者均为印花税纳税人。"
     scopeNote := "应税凭证范围与证券交易定义按第2、3条另核；免征情形按第12条另核，本地位不排除免征。"
     externalFacts := ["是否在境内书立应税凭证或者进行证券交易",
       "是否在境外书立在境内使用的应税凭证"] },
   fun domestic foreignUsed => domestic.or foreignUsed⟩

theorem taxpayerStatus_established_iff
    (domestic foreignUsed : FactStatus) :
    taxpayerStatus.expected domestic foreignUsed = .established ↔
      domestic = .established ∨ foreignUsed = .established := by
  cases domestic <;> cases foreignUsed <;> decide

theorem taxpayerStatus_negated_iff
    (domestic foreignUsed : FactStatus) :
    taxpayerStatus.expected domestic foreignUsed = .negated ↔
      domestic = .negated ∧ foreignUsed = .negated := by
  cases domestic <;> cases foreignUsed <;> decide

theorem taxpayerStatus_undetermined_cases :
    taxpayerStatus.expected .established .undetermined =
        .established ∧
      taxpayerStatus.expected .negated .undetermined =
        .undetermined ∧
      taxpayerStatus.expected .undetermined .undetermined =
        .undetermined := by
  exact ⟨rfl, rfl, rfl⟩

/-- 应纳税额（第8条，辅引第4条）：按照计税依据乘以适用税率计算，
税目、税率依照所附税目税率表执行。计税依据或者税率为负时不
产生金额，不编码为零。 -/
@[legal_model] def taxAmount :
    LegalModel (Rat → Rat → Option Rat) :=
  ⟨{ source := SourceText.inEdition ⟨"cn_05_063", "2021-06-10"⟩ (.ordinary 8) "1"
        "印花税的应纳税额按照计税依据乘以适用税率计算。"
     supporting :=
       [⟨SourceText.inEdition ⟨"cn_05_063", "2021-06-10"⟩ (.ordinary 4) "1"
          "印花税的税目、税率，依照本法所附《印花税税目税率表》执行。",
         .relatedProvision, "适用税率依照所附税目税率表核定。"⟩]
     methods := [.literal, .systematic]
     conclusion := "应纳税额为计税依据乘以依照所附税目税率表核定的适用税率。"
     scopeNote := "计税依据按第5至7条另核，附表各税目具体税率数值不在本模型内；免征情形另核。"
     externalFacts := ["计税依据（人民币元，精确有理数）",
       "依照所附税目税率表核定的适用税率（精确有理数）"] },
   fun basis rate =>
     if 0 ≤ basis ∧ 0 ≤ rate then some (basis * rate) else none⟩

theorem taxAmount_of_nonneg (basis rate : Rat)
    (hb : 0 ≤ basis) (hr : 0 ≤ rate) :
    taxAmount.expected basis rate = some (basis * rate) := by
  simp [taxAmount, hb, hr]

theorem taxAmount_invalid_none (basis rate : Rat)
    (h : basis < 0 ∨ rate < 0) :
    taxAmount.expected basis rate = none := by
  simp only [taxAmount]
  split
  · rename_i hc
    rcases h with h | h <;> grind
  · rfl

theorem taxAmount_monotone_basis (a b rate : Rat)
    (ha : 0 ≤ a) (hab : a ≤ b) (hr : 0 ≤ rate) :
    ∃ x y, taxAmount.expected a rate = some x ∧
      taxAmount.expected b rate = some y ∧ x ≤ y := by
  refine ⟨a * rate, b * rate, taxAmount_of_nonneg a rate ha hr,
    taxAmount_of_nonneg b rate (by grind) hr, ?_⟩
  have h1 : 0 ≤ (b - a) * rate := Rat.mul_nonneg (by grind) hr
  grind

theorem taxAmount_zero_basis (rate : Rat) (hr : 0 ≤ rate) :
    taxAmount.expected 0 rate = some 0 := by
  rw [taxAmount_of_nonneg 0 rate (by grind) hr]
  grind

/-- 同一应税凭证两个税目事项（第9条）：分别列明金额的按照各自
适用的税目税率分别计算应纳税额，未分别列明金额的从高适用税率。
输入为凭证总金额与第一税目金额（第二税目金额为总金额减第一
税目金额），两税率均为依照税目税率表核定的适用税率。是否分别
列明未定、金额越界或者税率为负时不产生金额。 -/
@[legal_model] def twoItemAmount :
    LegalModel (FactStatus → Rat → Rat → Rat → Rat → Option Rat) :=
  ⟨{ source := SourceText.inEdition ⟨"cn_05_063", "2021-06-10"⟩ (.ordinary 9) "1"
        "同一应税凭证载有两个以上税目事项并分别列明金额的，按照各自适用的税目税率分别计算应纳税额；未分别列明金额的，从高适用税率。"
     methods := [.literal]
     conclusion := "两税目分别列明金额的分别计算应纳税额，未分别列明的按总金额从高适用税率。"
     scopeNote := "本模型只核两个税目事项；三个以上税目事项的从高口径与本条同一规则，待法学复核是否需另建模。"
     externalFacts := ["两个税目事项是否分别列明金额",
       "应税凭证总金额（人民币元，精确有理数）",
       "第一税目事项金额（人民币元，精确有理数）",
       "第一税目适用税率（精确有理数）",
       "第二税目适用税率（精确有理数）"] },
   fun listed total first rate1 rate2 =>
     if 0 ≤ total ∧ 0 ≤ first ∧ first ≤ total ∧
         0 ≤ rate1 ∧ 0 ≤ rate2 then
       match listed with
       | .established => some (first * rate1 + (total - first) * rate2)
       | .negated => some (total * max rate1 rate2)
       | .undetermined => none
     else none⟩

theorem twoItemAmount_listed (total first rate1 rate2 : Rat)
    (ht : 0 ≤ total) (hf : 0 ≤ first) (hft : first ≤ total)
    (h1 : 0 ≤ rate1) (h2 : 0 ≤ rate2) :
    twoItemAmount.expected .established total first rate1 rate2 =
      some (first * rate1 + (total - first) * rate2) := by
  simp [twoItemAmount, ht, hf, hft, h1, h2]

theorem twoItemAmount_unlisted (total first rate1 rate2 : Rat)
    (ht : 0 ≤ total) (hf : 0 ≤ first) (hft : first ≤ total)
    (h1 : 0 ≤ rate1) (h2 : 0 ≤ rate2) :
    twoItemAmount.expected .negated total first rate1 rate2 =
      some (total * max rate1 rate2) := by
  simp [twoItemAmount, ht, hf, hft, h1, h2]

theorem twoItemAmount_undetermined_none
    (total first rate1 rate2 : Rat) :
    twoItemAmount.expected .undetermined total first rate1 rate2 =
      none := by
  simp only [twoItemAmount]
  split
  · rfl
  · rfl

theorem twoItemAmount_invalid_none (listed : FactStatus)
    (total first rate1 rate2 : Rat)
    (h : total < 0 ∨ first < 0 ∨ total < first ∨
      rate1 < 0 ∨ rate2 < 0) :
    twoItemAmount.expected listed total first rate1 rate2 = none := by
  simp only [twoItemAmount]
  split
  · rename_i hc
    rcases h with h | h | h | h | h <;> grind
  · rfl

/-- 从高适用税率的结果不低于分别计算的结果：未分别列明金额的
代价恒非负，两税率相等时两结果相等。 -/
theorem twoItemAmount_unlisted_ge_listed
    (total first rate1 rate2 : Rat)
    (ht : 0 ≤ total) (hf : 0 ≤ first) (hft : first ≤ total)
    (h1 : 0 ≤ rate1) (h2 : 0 ≤ rate2) :
    ∃ x y, twoItemAmount.expected .established total first rate1
        rate2 = some x ∧
      twoItemAmount.expected .negated total first rate1 rate2 =
        some y ∧ x ≤ y := by
  refine ⟨first * rate1 + (total - first) * rate2,
    total * max rate1 rate2,
    twoItemAmount_listed total first rate1 rate2 ht hf hft h1 h2,
    twoItemAmount_unlisted total first rate1 rate2 ht hf hft h1 h2,
    ?_⟩
  have hm1 : rate1 ≤ max rate1 rate2 := by grind
  have hm2 : rate2 ≤ max rate1 rate2 := by grind
  have ha : first * rate1 ≤ first * max rate1 rate2 :=
    Rat.mul_le_mul_of_nonneg_left hm1 hf
  have hb : (total - first) * rate2 ≤
      (total - first) * max rate1 rate2 :=
    Rat.mul_le_mul_of_nonneg_left hm2 (by grind)
  have hc : first * max rate1 rate2 +
        (total - first) * max rate1 rate2 =
      total * max rate1 rate2 := by grind
  grind

theorem twoItemAmount_equal_rates (total first rate : Rat)
    (ht : 0 ≤ total) (hf : 0 ≤ first) (hft : first ≤ total)
    (hr : 0 ≤ rate) :
    twoItemAmount.expected .established total first rate rate =
      twoItemAmount.expected .negated total first rate rate := by
  rw [twoItemAmount_listed total first rate rate ht hf hft hr hr,
    twoItemAmount_unlisted total first rate rate ht hf hft hr hr]
  congr 1
  grind

/-- 同一应税凭证两方当事人（第10条）：按照各自涉及的金额分别
计算应纳税额。两方金额与适用税率均为非负时，两方税额分别为
各自金额乘以适用税率，合计为两方金额之和乘以适用税率；非法
输入不产生金额。 -/
@[legal_model] def twoPartyAmounts :
    LegalModel (Rat → Rat → Rat → Option (Rat × Rat)) :=
  ⟨{ source := SourceText.inEdition ⟨"cn_05_063", "2021-06-10"⟩ (.ordinary 10) "1"
        "同一应税凭证由两方以上当事人书立的，按照各自涉及的金额分别计算应纳税额。"
     methods := [.literal]
     conclusion := "两方当事人按照各自涉及的金额分别计算应纳税额。"
     scopeNote := "本模型只核两方且同一适用税率；三方以上与各方税目不同时的口径待法学复核。"
     externalFacts := ["第一方涉及的金额（人民币元，精确有理数）",
       "第二方涉及的金额（人民币元，精确有理数）",
       "适用税率（精确有理数）"] },
   fun first second rate =>
     if 0 ≤ first ∧ 0 ≤ second ∧ 0 ≤ rate
     then some (first * rate, second * rate) else none⟩

theorem twoPartyAmounts_of_nonneg (first second rate : Rat)
    (hf : 0 ≤ first) (hs : 0 ≤ second) (hr : 0 ≤ rate) :
    twoPartyAmounts.expected first second rate =
      some (first * rate, second * rate) := by
  simp [twoPartyAmounts, hf, hs, hr]

theorem twoPartyAmounts_invalid_none (first second rate : Rat)
    (h : first < 0 ∨ second < 0 ∨ rate < 0) :
    twoPartyAmounts.expected first second rate = none := by
  simp only [twoPartyAmounts]
  split
  · rename_i hc
    rcases h with h | h | h <;> grind
  · rfl

theorem twoPartyAmounts_sum (first second rate : Rat)
    (hf : 0 ≤ first) (hs : 0 ≤ second) (hr : 0 ≤ rate) :
    ∃ x y, twoPartyAmounts.expected first second rate =
        some (x, y) ∧ x + y = (first + second) * rate := by
  refine ⟨first * rate, second * rate,
    twoPartyAmounts_of_nonneg first second rate hf hs hr, by grind⟩

/-- 营业账簿增加部分（第11条）：已缴纳印花税的营业账簿，以后
年度记载的实收资本（股本）、资本公积合计金额比已缴纳印花税的
合计金额增加的，按照增加部分计算应纳税额。未增加时本条不给出
结论，不编码为零税额；负金额或者负税率不产生金额。 -/
@[legal_model] def ledgerIncreaseAmount :
    LegalModel (Rat → Rat → Rat → Option Rat) :=
  ⟨{ source := SourceText.inEdition ⟨"cn_05_063", "2021-06-10"⟩ (.ordinary 11) "1"
        "已缴纳印花税的营业账簿，以后年度记载的实收资本（股本）、资本公积合计金额比已缴纳印花税的实收资本（股本）、资本公积合计金额增加的，按照增加部分计算应纳税额。"
     methods := [.literal]
     conclusion := "营业账簿以后年度合计金额增加的，按照增加部分乘以适用税率计算应纳税额。"
     scopeNote := "合计金额未增加时本条无结论，不推定退税或者零税额；适用税率依照税目税率表核定。"
     externalFacts := ["已缴纳印花税的实收资本（股本）、资本公积合计金额（人民币元，精确有理数）",
       "以后年度记载的实收资本（股本）、资本公积合计金额（人民币元，精确有理数）",
       "适用税率（精确有理数）"] },
   fun paidBasis currentBasis rate =>
     if 0 ≤ paidBasis ∧ paidBasis < currentBasis ∧ 0 ≤ rate
     then some ((currentBasis - paidBasis) * rate) else none⟩

theorem ledgerIncreaseAmount_of_increase
    (paidBasis currentBasis rate : Rat)
    (hp : 0 ≤ paidBasis) (hi : paidBasis < currentBasis)
    (hr : 0 ≤ rate) :
    ledgerIncreaseAmount.expected paidBasis currentBasis rate =
      some ((currentBasis - paidBasis) * rate) := by
  simp [ledgerIncreaseAmount, hp, hi, hr]

theorem ledgerIncreaseAmount_no_increase_none
    (paidBasis currentBasis rate : Rat)
    (h : currentBasis ≤ paidBasis) :
    ledgerIncreaseAmount.expected paidBasis currentBasis rate =
      none := by
  simp only [ledgerIncreaseAmount]
  split
  · rename_i hc
    grind
  · rfl

theorem ledgerIncreaseAmount_invalid_none
    (paidBasis currentBasis rate : Rat)
    (h : paidBasis < 0 ∨ rate < 0) :
    ledgerIncreaseAmount.expected paidBasis currentBasis rate =
      none := by
  simp only [ledgerIncreaseAmount]
  split
  · rename_i hc
    rcases h with h | h <;> grind
  · rfl

theorem ledgerIncreaseAmount_monotone_current
    (paidBasis a b rate : Rat)
    (hp : 0 ≤ paidBasis) (ha : paidBasis < a) (hab : a ≤ b)
    (hr : 0 ≤ rate) :
    ∃ x y, ledgerIncreaseAmount.expected paidBasis a rate =
        some x ∧
      ledgerIncreaseAmount.expected paidBasis b rate = some y ∧
        x ≤ y := by
  refine ⟨(a - paidBasis) * rate, (b - paidBasis) * rate,
    ledgerIncreaseAmount_of_increase paidBasis a rate hp ha hr,
    ledgerIncreaseAmount_of_increase paidBasis b rate hp
      (by grind) hr, ?_⟩
  have h1 : 0 ≤ (b - a) * rate := Rat.mul_nonneg (by grind) hr
  grind

-- 法源定位回归。仅扰动条号不会改变计算结果，须另查主引与辅引。
example :
    ([taxpayerStatus.reading.source, taxAmount.reading.source,
      twoItemAmount.reading.source, twoPartyAmounts.reading.source,
      ledgerIncreaseAmount.reading.source] ++
      taxpayerStatus.reading.supporting.map (·.source) ++
      taxAmount.reading.supporting.map (·.source)).map
        (fun x => (x.provision.article, x.provision.paragraph)) =
      [(.ordinary 1, "1"), (.ordinary 8, "1"), (.ordinary 9, "1"), (.ordinary 10, "1"), (.ordinary 11, "1"),
       (.ordinary 1, "2"), (.ordinary 4, "1")] := by
  decide


/-! ## 第 1、8–11 条逐条原文—规则机器核验映射与投影 -/

/-- 本模块覆盖条款的逐字规范分句枚举（用于逐条原文—规则机器核验）。 -/
@[legal_model, legal_non_action] inductive TaxpayerCalcNormClause where
  | art1p1
  | art1p2
  | art8p1
  | art9p1
  | art10p1
  | art11p1
  deriving DecidableEq, Repr

@[legal_model] def art1p1Model : LegalModel (List TaxpayerCalcNormClause) :=
  (SourceText.inEdition ⟨"cn_05_063", "2021-06-10"⟩ (.ordinary 1) "1"
    "在中华人民共和国境内书立应税凭证、进行证券交易的单位和个人，为印花税的纳税人，应当依照本法规定缴纳印花税。").literalModel
    "第 1 条第 1 款规范文本的逐字法源绑定与语义对照。"
    "对应《印花税法》第 1 条第 1 款单条规范。"
    [.art1p1]

@[legal_model] def art1p1Mapping : EnumerationMapping art1p1Model :=
  art1p1Model.mapSingleExplicit "在中华人民共和国境内书立应税凭证、进行证券交易的单位和个人，为印花税的纳税人，应当依照本法规定缴纳印花税" [.art1p1]

@[norm_projection] def art1p1Projection : EnumerationProjection art1p1Model :=
  art1p1Mapping.statement .duty "在中华人民共和国境内书立应税凭证、进行证券交易的单位和个人"
    (decode := art1p1Mapping.decodeWrapped "在中华人民共和国境内书立应税凭证、进行证券交易的单位和个人，为印花税的纳税人，应当依照本法规定" "")
    (prerequisites := ["在中华人民共和国境内书立应税凭证、进行证券交易"])

@[legal_model] def art1p2Model : LegalModel (List TaxpayerCalcNormClause) :=
  (SourceText.inEdition ⟨"cn_05_063", "2021-06-10"⟩ (.ordinary 1) "2"
    "在中华人民共和国境外书立在境内使用的应税凭证的单位和个人，应当依照本法规定缴纳印花税。").literalModel
    "第 1 条第 2 款规范文本的逐字法源绑定与语义对照。"
    "对应《印花税法》第 1 条第 2 款单条规范。"
    [.art1p2]

@[legal_model] def art1p2Mapping : EnumerationMapping art1p2Model :=
  art1p2Model.mapSingleExplicit "在中华人民共和国境外书立在境内使用的应税凭证的单位和个人，应当依照本法规定缴纳印花税" [.art1p2]

@[norm_projection] def art1p2Projection : EnumerationProjection art1p2Model :=
  art1p2Mapping.statement .duty "在中华人民共和国境外书立在境内使用的应税凭证的单位和个人"
    (decode := art1p2Mapping.decodeWrapped "在中华人民共和国境外书立在境内使用的应税凭证的单位和个人，应当依照本法规定" "")
    (prerequisites := ["在中华人民共和国境外书立应税凭证", "应税凭证在境内使用"])

@[legal_model] def art8p1Model : LegalModel (List TaxpayerCalcNormClause) :=
  (SourceText.inEdition ⟨"cn_05_063", "2021-06-10"⟩ (.ordinary 8) "1"
    "印花税的应纳税额按照计税依据乘以适用税率计算。").literalModel
    "第 8 条第 1 款规范文本的逐字法源绑定与语义对照。"
    "对应《印花税法》第 8 条第 1 款单条规范。"
    [.art8p1]

@[legal_model] def art8p1Mapping : EnumerationMapping art8p1Model :=
  art8p1Model.mapSingleExplicit "印花税的应纳税额按照计税依据乘以适用税率计算" [.art8p1]

@[norm_projection] def art8p1Projection : EnumerationProjection art8p1Model :=
  art8p1Mapping.statement .procedure "纳税人"

@[legal_model] def art9p1Model : LegalModel (List TaxpayerCalcNormClause) :=
  (SourceText.inEdition ⟨"cn_05_063", "2021-06-10"⟩ (.ordinary 9) "1"
    "同一应税凭证载有两个以上税目事项并分别列明金额的，按照各自适用的税目税率分别计算应纳税额；未分别列明金额的，从高适用税率。").literalModel
    "第 9 条第 1 款规范文本的逐字法源绑定与语义对照。"
    "对应《印花税法》第 9 条第 1 款单条规范。"
    [.art9p1]

@[legal_model] def art9p1Mapping : EnumerationMapping art9p1Model :=
  art9p1Model.mapSingleExplicit "同一应税凭证载有两个以上税目事项并分别列明金额的，按照各自适用的税目税率分别计算应纳税额；未分别列明金额的，从高适用税率" [.art9p1]

@[norm_projection] def art9p1Projection : EnumerationProjection art9p1Model :=
  art9p1Mapping.statement .procedure "纳税人"
    (decode := art9p1Mapping.decodeWrapped "同一应税凭证载有两个以上税目事项并分别列明金额的，" "")
    (prerequisites := ["同一应税凭证载有两个以上税目事项并分别列明金额"])

@[legal_model] def art10p1Model : LegalModel (List TaxpayerCalcNormClause) :=
  (SourceText.inEdition ⟨"cn_05_063", "2021-06-10"⟩ (.ordinary 10) "1"
    "同一应税凭证由两方以上当事人书立的，按照各自涉及的金额分别计算应纳税额。").literalModel
    "第 10 条第 1 款规范文本的逐字法源绑定与语义对照。"
    "对应《印花税法》第 10 条第 1 款单条规范。"
    [.art10p1]

@[legal_model] def art10p1Mapping : EnumerationMapping art10p1Model :=
  art10p1Model.mapSingleExplicit "同一应税凭证由两方以上当事人书立的，按照各自涉及的金额分别计算应纳税额" [.art10p1]

@[norm_projection] def art10p1Projection : EnumerationProjection art10p1Model :=
  art10p1Mapping.statement .duty "书立应税凭证的两方以上当事人"
    (decode := art10p1Mapping.decodeWrapped "同一应税凭证由两方以上当事人书立的，" "")
    (prerequisites := ["同一应税凭证由两方以上当事人书立"])

@[legal_model] def art11p1Model : LegalModel (List TaxpayerCalcNormClause) :=
  (SourceText.inEdition ⟨"cn_05_063", "2021-06-10"⟩ (.ordinary 11) "1"
    "已缴纳印花税的营业账簿，以后年度记载的实收资本（股本）、资本公积合计金额比已缴纳印花税的实收资本（股本）、资本公积合计金额增加的，按照增加部分计算应纳税额。").literalModel
    "第 11 条第 1 款规范文本的逐字法源绑定与语义对照。"
    "对应《印花税法》第 11 条第 1 款单条规范。"
    [.art11p1]

@[legal_model] def art11p1Mapping : EnumerationMapping art11p1Model :=
  art11p1Model.mapSingleExplicit "已缴纳印花税的营业账簿，以后年度记载的实收资本（股本）、资本公积合计金额比已缴纳印花税的实收资本（股本）、资本公积合计金额增加的，按照增加部分计算应纳税额" [.art11p1]

@[norm_projection] def art11p1Projection : EnumerationProjection art11p1Model :=
  art11p1Mapping.statement .duty "营业账簿纳税人"
    (decode := art11p1Mapping.decodeWrapped "已缴纳印花税的营业账簿，以后年度记载的实收资本（股本）、资本公积合计金额比已缴纳印花税的实收资本（股本）、资本公积合计金额增加的，" "")
    (prerequisites := ["已缴纳印花税的营业账簿", "以后年度记载的实收资本（股本）、资本公积合计金额比已缴纳印花税的实收资本（股本）、资本公积合计金额增加"])
    (proceduralTiming := some "以后年度")

/-! ## 第8至10条合用：同一凭证按人逐项比较 -/

open CnLaw.Semantics.StampTaxSchedules

/-- 每个税目共用一个十万分率，各方涉及金额分别以分计。 -/
@[legal_model] structure JointItem (n : Nat) where
  rate : Nat
  amount : Fin (n + 2) → Nat

/-- 只做矩阵取列，保留零金额和重复税率。 -/
@[legal_auxiliary "把指定当事人的金额与原税率配对，适配既有 ScheduleItem 接口"]
def partyColumn {n : Nat} (p : Fin (n + 2)) (xs : List (JointItem n)) : List ScheduleItem :=
  xs.map fun x => ⟨x.amount p, x.rate⟩

/-- 输出指定当事人的可能税额（十万分之一分）。待核时按分别计算、从高
计算的顺序给出不同金额；只有一个金额也不能反推凭证已分别列明。 -/
@[legal_model] def jointTaxChoices :
    LegalModel ((n : Nat) → FactStatus → JointItem n → JointItem n → List (JointItem n) →
      Fin (n + 2) → List Nat) :=
  ⟨{ source := SourceText.inEdition ⟨"cn_05_063", "2021-06-10"⟩ (.ordinary 10) "1"
        "同一应税凭证由两方以上当事人书立的，按照各自涉及的金额分别计算应纳税额。"
     supporting :=
       [⟨SourceText.inEdition ⟨"cn_05_063", "2021-06-10"⟩ (.ordinary 9) "1"
          "同一应税凭证载有两个以上税目事项并分别列明金额的，按照各自适用的税目税率分别计算应纳税额；未分别列明金额的，从高适用税率。",
         .relatedProvision, "凭证是否分别列明金额决定适用的税率。"⟩,
        ⟨SourceText.inEdition ⟨"cn_05_063", "2021-06-10"⟩ (.ordinary 8) "1"
          "印花税的应纳税额按照计税依据乘以适用税率计算。",
         .relatedProvision, "各方按其计税依据与税率相乘。"⟩]
     methods := [.literal, .systematic]
     conclusion := "按各方涉及金额分别计税，未分别列明税目金额时适用最高税率。"
     scopeNote := "各方均适用同一组税目，各方各项计税依据已核。未列明各纳税人涉及金额时的分摊、减免与征收舍入另核。"
     externalFacts := ["同一应税凭证是否分别列明税目金额", "各方各项已核计税依据（分）", "各项适用十万分率"] },
   fun _ listed a b rest p =>
     let xs := partyColumn p (a :: b :: rest)
     let low := separateItemsTax xs
     let high := combinedHighestRateTax xs
     match listed with
     | .established => [low]
     | .negated => [high]
     | .undetermined => if low = high then [low] else [low, high]⟩

/-- 分列时只用该方各项金额；同一金额可同时涉及其他当事人。 -/
theorem joint_listed_amount {n : Nat} (a b : JointItem n) (rest : List (JointItem n))
    (p : Fin (n + 2)) :
    jointTaxChoices.expected n .established a b rest p =
      [((a :: b :: rest).map fun x => x.amount p * x.rate).sum] := by
  have aux (xs : List (JointItem n)) :
      separateItemsTax (partyColumn p xs) = (xs.map fun x => x.amount p * x.rate).sum := by
    induction xs <;> simp_all [partyColumn, separateItemsTax, computeTaxPer100k]
  exact congrArg (fun k => [k]) (aux (a :: b :: rest))

/-- 未分列时以该方总额乘凭证最高税率。 -/
theorem joint_unlisted_amount {n : Nat} (a b : JointItem n) (rest : List (JointItem n))
    (p : Fin (n + 2)) :
    jointTaxChoices.expected n .negated a b rest p =
      [((a :: b :: rest).map fun x => x.amount p).sum *
        ((a :: b :: rest).map JointItem.rate).foldr Nat.max 0] := by
  have aux (xs : List (JointItem n)) :
      sumItemAmounts (partyColumn p xs) = (xs.map fun x => x.amount p).sum ∧
      maxItemRate (partyColumn p xs) = (xs.map JointItem.rate).foldr Nat.max 0 := by
    induction xs <;> simp_all [partyColumn, sumItemAmounts, maxItemRate]
  obtain ⟨hs, hm⟩ := aux (a :: b :: rest)
  change [sumItemAmounts _ * maxItemRate _] = _
  rw [hs, hm]

/-- 待核时保留两条路径的确切金额；相等时只报一个金额。 -/
theorem joint_pending_amounts {n : Nat} (a b : JointItem n) (rest : List (JointItem n))
    (p : Fin (n + 2)) :
    let xs := partyColumn p (a :: b :: rest)
    jointTaxChoices.expected n .undetermined a b rest p =
      if separateItemsTax xs < combinedHighestRateTax xs then
        [separateItemsTax xs, combinedHighestRateTax xs] else [combinedHighestRateTax xs] := by
  intro xs
  have le := art9_separate_listing_le_highest_rate xs
  change (if separateItemsTax xs = combinedHighestRateTax xs then [separateItemsTax xs]
    else [separateItemsTax xs, combinedHighestRateTax xs]) = _
  split
  · next h => simp [h]
  · next h => simp [Nat.lt_of_le_of_ne le h]

/-- 待核时恰在该方有正金额落在严格较低税率上时才有两个不同备选。 -/
theorem joint_pending_two_iff {n : Nat} (a b : JointItem n) (rest : List (JointItem n))
    (p : Fin (n + 2)) :
    (jointTaxChoices.expected n .undetermined a b rest p).length = 2 ↔
      ∃ x ∈ a :: b :: rest, 0 < x.amount p ∧
        x.rate < maxItemRate (partyColumn p (a :: b :: rest)) := by
  have strictBound (xs : List ScheduleItem) (m : Nat) (h : maxItemRate xs ≤ m) :
      separateItemsTax xs ≤ sumItemAmounts xs * m ∧
      (separateItemsTax xs < sumItemAmounts xs * m ↔
        ∃ x ∈ xs, 0 < x.amountFen ∧ x.ratePer100k < m) := by
    induction xs with
    | nil => simp [separateItemsTax, sumItemAmounts]
    | cons x xs ih =>
      simp only [maxItemRate, Nat.max_def] at h
      have hx : x.ratePer100k ≤ m := by split at h <;> omega
      obtain ⟨hle, hlt⟩ := ih (by split at h <;> omega)
      have hmul := Nat.mul_le_mul_left x.amountFen hx
      have hs : x.amountFen * x.ratePer100k < x.amountFen * m ↔
          0 < x.amountFen ∧ x.ratePer100k < m := by
        constructor
        · intro ht
          constructor
          · apply Nat.pos_of_ne_zero
            intro hz
            simp [hz] at ht
          · exact Nat.lt_of_not_ge fun hr => (Nat.not_lt_of_ge (Nat.mul_le_mul_left _ hr)) ht
        · exact fun ⟨hp, hr⟩ => Nat.mul_lt_mul_of_pos_left hr hp
      simp only [separateItemsTax, sumItemAmounts, computeTaxPer100k, Nat.add_mul,
        List.mem_cons, or_and_right, exists_or, exists_eq_left, ← hlt, ← hs]
      omega

  let xs := partyColumn p (a :: b :: rest)
  have h : (∃ x ∈ xs, 0 < x.amountFen ∧ x.ratePer100k < maxItemRate xs) ↔
      ∃ x ∈ a :: b :: rest, 0 < x.amount p ∧ x.rate < maxItemRate xs := by
    simp only [xs, partyColumn, List.mem_map]
    constructor
    · rintro ⟨_, ⟨x, hx, rfl⟩, hp⟩
      exact ⟨x, hx, hp⟩
    · rintro ⟨x, hx, hp⟩
      exact ⟨_, ⟨x, hx, rfl⟩, hp⟩
  rw [← h, ← (strictBound xs _ (Nat.le_refl _)).2]
  rw [joint_pending_amounts]
  change (if separateItemsTax xs < combinedHighestRateTax xs then
    [separateItemsTax xs, combinedHighestRateTax xs] else [combinedHighestRateTax xs]).length = 2 ↔
      separateItemsTax xs < combinedHighestRateTax xs
  split <;> rename_i hlt <;> simp [hlt]

/-- 同一凭证未分列时，两方涉及总额相同即税额相同，不要求分项相同。 -/
theorem joint_same_total_unlisted {n : Nat} (a b : JointItem n) (rest : List (JointItem n))
    (p q : Fin (n + 2))
    (h : ((a :: b :: rest).map fun x => x.amount p).sum =
         ((a :: b :: rest).map fun x => x.amount q).sum) :
    jointTaxChoices.expected n .negated a b rest p =
      jointTaxChoices.expected n .negated a b rest q := by
  rw [joint_unlisted_amount, joint_unlisted_amount, h]

/-- 三方三项，最高税率在末项。前两方总额相同，第二方的低率项金额均为零。 -/
example :
    let a : JointItem 1 := ⟨30, fun p => if p.val = 0 then 10000 else 0⟩
    let b : JointItem 1 := ⟨50, fun p => if p.val = 2 then 1 else 0⟩
    let c : JointItem 1 := ⟨100, fun p => if p.val = 1 then 20000 else 10000⟩
    jointTaxChoices.expected 1 .undetermined a b [c] 0 = [1300000, 2000000] ∧
    jointTaxChoices.expected 1 .undetermined a b [c] 1 = [2000000] ∧
    jointTaxChoices.expected 1 .undetermined a b [c] 2 = [1000050, 1000100] := by decide

/-- 两方两项即进入规则。相同税率、零总额不产生虚假差额。 -/
example :
    let a : JointItem 0 := ⟨30, fun p => p.val⟩
    jointTaxChoices.expected 0 .undetermined a a [] 0 = [0] ∧
    jointTaxChoices.expected 0 .undetermined a a [] 1 = [60] ∧
    jointTaxChoices.expected 0 .established a ⟨50, fun _ => 2⟩ [] 1 = [130] ∧
    jointTaxChoices.expected 0 .negated a ⟨50, fun _ => 2⟩ [] 1 = [150] := by decide

-- 主引与两条辅引必须与既有逐款投影的法源完全一致，包括版别、款次和引文。
example :
    jointTaxChoices.reading.source :: jointTaxChoices.reading.supporting.map (·.source) =
      [art10p1Model.reading.source, art9p1Model.reading.source, art8p1Model.reading.source] := by
  rfl

end CnLaw.Semantics.Economic.StampDuty.TaxpayerAndCalculation
