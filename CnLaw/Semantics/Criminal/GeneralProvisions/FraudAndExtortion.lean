import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国刑法》分则第五章诈骗罪、敲诈勒索罪及两高司法解释边界

主法依据：《中华人民共和国刑法》（2024-03-01 施行版，`cn_08_001`）第 266 条（诈骗罪）、第 274 条（敲诈勒索罪），
并关联总则第 23、25、26、37 条及分则第 279 条（招摇撞骗罪）。
配套有权司法解释（均按逐字核对原文就近关联）：
- 《最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释》（法释〔2011〕7号，2011-04-08 施行，待登记键 `fashi_2011_7`）第 1—10 条
- 《最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释》（法释〔2013〕10号，2013-04-27 施行，待登记键 `fashi_2013_10`）第 1—8 条

统一货币计量单位：人民币整数“分”（`1 元 = 100 分`，`1 万元 = 1_000_000 分`），
百分比门槛一律采用自然数交叉相乘（`50%` 即 `largerFloorFen ≤ 2 * amountFen`，`80%` 即 `4 * floorFen ≤ 5 * amountFen`），
全程无浮点运算、无除法截断近似。
三值事实 `FactStatus` 中 `.negated` 仅表示所核定的该项要件经查否定，`.undetermined` 保留证据未决；
模型输出仅核对法定构成要件、法定刑档位触发条件与罚金法定上下限，不替代个案具体量刑裁量。
-/

namespace CnLaw.Semantics.Criminal.GeneralProvisions.FraudAndExtortion

open CnLaw CnLaw.Organization

@[legal_auxiliary "复用三值析取的确证等价条件，供各条充要定理化简"]
private theorem either (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "复用三值析取的否定等价条件，供分层否定分支化简"]
private theorem neither (a b : FactStatus) :
    a.or b = .negated ↔ a = .negated ∧ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "复用三值否定的确证与否定等价条件，供消极要件与除外条款化简"]
private theorem negative (a : FactStatus) :
    (a.not = .established ↔ a = .negated) ∧
    (a.not = .negated ↔ a = .established) := by
  cases a <;> decide

@[legal_auxiliary "三值合取与析取的吸收律辅助引理"]
private theorem fact_absorb (a : FactStatus) :
    a.and .negated = .negated ∧ (.negated : FactStatus).and a = .negated ∧
    a.or .established = .established ∧ (.established : FactStatus).or a = .established ∧
    (.established : FactStatus).and a = a ∧ a.and .established = a := by
  cases a <;> decide

@[legal_auxiliary "将已查明自然数与法定下限比较映射为三值确证或否定"]
private def atLeastStatus (threshold actual : Nat) : FactStatus :=
  if threshold ≤ actual then .established else .negated

@[legal_auxiliary "自然数下限三值判定的充要条件与反面判定"]
private theorem atLeastStatus_iff (threshold actual : Nat) :
    (atLeastStatus threshold actual = .established ↔ threshold ≤ actual) ∧
    (atLeastStatus threshold actual = .negated ↔ actual < threshold) := by
  unfold atLeastStatus
  by_cases h : threshold ≤ actual
  · simp [h]
  · simp [h]
    omega

@[legal_auxiliary "三档分层输出的定罪状态投影辅助引理"]
private theorem layered3_fst {α : Type} (liab tier3 tier2 : FactStatus) (hi mid lo : α) :
    (match liab with
     | .established =>
       match tier3, tier2 with
       | .established, _ => (FactStatus.established, some hi)
       | .negated, .established => (.established, some mid)
       | .negated, .negated => (.established, some lo)
       | _, _ => (.established, none)
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)).1 = liab := by
  cases liab <;> cases tier3 <;> cases tier2 <;> rfl

@[legal_auxiliary "三档分层输出命中最高档的充要辅助引理"]
private theorem layered3_top_iff {α : Type} [DecidableEq α] (liab tier3 tier2 : FactStatus)
    (hi mid lo : α) (h32 : hi ≠ mid) (h31 : hi ≠ lo) :
    (match liab with
     | .established =>
       match tier3, tier2 with
       | .established, _ => (FactStatus.established, some hi)
       | .negated, .established => (.established, some mid)
       | .negated, .negated => (.established, some lo)
       | _, _ => (.established, none)
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)) = (.established, some hi) ↔
      liab = .established ∧ tier3 = .established := by
  cases liab <;> cases tier3 <;> cases tier2 <;> simp [h32.symm, h31.symm]

@[legal_auxiliary "三档分层输出命中中间档的充要辅助引理"]
private theorem layered3_mid_iff {α : Type} [DecidableEq α] (liab tier3 tier2 : FactStatus)
    (hi mid lo : α) (h32 : hi ≠ mid) (h21 : mid ≠ lo) :
    (match liab with
     | .established =>
       match tier3, tier2 with
       | .established, _ => (FactStatus.established, some hi)
       | .negated, .established => (.established, some mid)
       | .negated, .negated => (.established, some lo)
       | _, _ => (.established, none)
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)) = (.established, some mid) ↔
      liab = .established ∧ tier3 = .negated ∧ tier2 = .established := by
  cases liab <;> cases tier3 <;> cases tier2 <;> simp [h32, h21.symm]

@[legal_auxiliary "三档分层输出命中基本档的充要辅助引理"]
private theorem layered3_lo_iff {α : Type} [DecidableEq α] (liab tier3 tier2 : FactStatus)
    (hi mid lo : α) (h31 : hi ≠ lo) (h21 : mid ≠ lo) :
    (match liab with
     | .established =>
       match tier3, tier2 with
       | .established, _ => (FactStatus.established, some hi)
       | .negated, .established => (.established, some mid)
       | .negated, .negated => (.established, some lo)
       | _, _ => (.established, none)
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)) = (.established, some lo) ↔
      liab = .established ∧ tier3 = .negated ∧ tier2 = .negated := by
  cases liab <;> cases tier3 <;> cases tier2 <;> simp [h31, h21]

@[legal_auxiliary "两档分层输出的定罪状态投影辅助引理"]
private theorem layered2_fst {α : Type} (liab high : FactStatus) (hi lo : α) :
    (match liab with
     | .established =>
       match high with
       | .established => (FactStatus.established, some hi)
       | .negated => (.established, some lo)
       | .undetermined => (.established, none)
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)).1 = liab := by
  cases liab <;> cases high <;> rfl

@[legal_auxiliary "两档分层输出命中高档的充要辅助引理"]
private theorem layered2_high_iff {α : Type} [DecidableEq α] (liab high : FactStatus)
    (hi lo : α) (hne : hi ≠ lo) :
    (match liab with
     | .established =>
       match high with
       | .established => (FactStatus.established, some hi)
       | .negated => (.established, some lo)
       | .undetermined => (.established, none)
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)) = (.established, some hi) ↔
      liab = .established ∧ high = .established := by
  cases liab <;> cases high <;> simp [hne.symm]

@[legal_auxiliary "已查明三值状态（非未决）之间的单调非减归纳关系"]
private inductive DetStatusLe : FactStatus → FactStatus → Prop where
  | neg_neg : DetStatusLe .negated .negated
  | neg_est : DetStatusLe .negated .established
  | est_est : DetStatusLe .established .established

@[legal_auxiliary "自然数下限比较对递增输入满足已查明三值单调关系"]
private theorem detStatusLe_atLeast (threshold m n : Nat) (hmn : m ≤ n) :
    DetStatusLe (atLeastStatus threshold m) (atLeastStatus threshold n) := by
  unfold atLeastStatus
  by_cases hm : threshold ≤ m <;> by_cases hn : threshold ≤ n
  · simp [hm, hn]
    exact .est_est
  · omega
  · simp [hm, hn]
    exact .neg_est
  · simp [hm, hn]
    exact .neg_neg

@[legal_auxiliary "任意已查明常量状态自身满足单调关系"]
private theorem detStatusLe_refl (x : FactStatus) (hx : x ≠ .undetermined) :
    DetStatusLe x x := by
  cases x with
  | established => exact .est_est
  | negated => exact .neg_neg
  | undetermined => exact False.elim (hx rfl)

@[legal_auxiliary "已查明三值单调关系对析取封闭"]
private theorem detStatusLe_or {a1 a2 b1 b2 : FactStatus}
    (ha : DetStatusLe a1 a2) (hb : DetStatusLe b1 b2) :
    DetStatusLe (a1.or b1) (a2.or b2) := by
  cases ha <;> cases hb <;> first | exact .neg_neg | exact .neg_est | exact .est_est

@[legal_auxiliary "已查明三值单调关系对合取封闭"]
private theorem detStatusLe_and {a1 a2 b1 b2 : FactStatus}
    (ha : DetStatusLe a1 a2) (hb : DetStatusLe b1 b2) :
    DetStatusLe (a1.and b1) (a2.and b2) := by
  cases ha <;> cases hb <;> first | exact .neg_neg | exact .neg_est | exact .est_est

@[legal_auxiliary "三档分层输出在各档触发条件均满足已查明单调关系时的通用序单调引理"]
private theorem layered3_rank_mono {α : Type}
    (rank : FactStatus × Option α → Nat)
    (hi mid lo : α)
    (hRank : rank (.negated, none) = 0 ∧ rank (.undetermined, none) = 0 ∧
             rank (.established, none) = 1 ∧ rank (.established, some lo) = 2 ∧
             rank (.established, some mid) = 3 ∧ rank (.established, some hi) = 4)
    (base t1m t1n t2m t2n t3m t3n : FactStatus) :
    DetStatusLe t1m t1n → DetStatusLe t2m t2n → DetStatusLe t3m t3n →
    rank (match base.and t1m with
          | .established =>
            match t3m, t2m with
            | .established, _ => (.established, some hi)
            | .negated, .established => (.established, some mid)
            | .negated, .negated => (.established, some lo)
            | _, _ => (.established, none)
          | .negated => (.negated, none)
          | .undetermined => (.undetermined, none)) ≤
    rank (match base.and t1n with
          | .established =>
            match t3n, t2n with
            | .established, _ => (.established, some hi)
            | .negated, .established => (.established, some mid)
            | .negated, .negated => (.established, some lo)
            | _, _ => (.established, none)
          | .negated => (.negated, none)
          | .undetermined => (.undetermined, none)) := by
  intro h1 h2 h3
  rcases hRank with ⟨r0, r0u, _, r2, r3, r4⟩
  cases base <;> cases h1 <;> cases h2 <;> cases h3 <;>
    simp only [FactStatus.and, r0, r0u, r2, r3, r4] <;> omega

/-! ## 第一部分：第 266 条诈骗罪 × 法释〔2011〕7号（2011-04-08 施行）第 1—10 条 -/

/-- 刑法第 266 条诈骗罪三档法定主刑与附加财产刑结构（最高档含无期徒刑及没收财产）。 -/
@[legal_model, legal_non_action] inductive FraudCustodialTier where
  | upToThreeYearsDetentionOrControl
  | threeToTenYears
  | tenYearsOrMoreOrLife
  deriving DecidableEq, Repr

@[legal_model] def fraudCustodialTiers : LegalModel (List FraudCustodialTier) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 266, "1"⟩,
        "诈骗公私财物，数额较大的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；数额巨大或者有其他严重情节的，处三年以上十年以下有期徒刑，并处罚金；数额特别巨大或者有其他特别严重情节的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产。本法另有规定的，依照规定。"⟩
     methods := [.literal]
     conclusion := "诈骗罪依次划分为三年以下有期徒刑/拘役/管制、三年以上十年以下有期徒刑、十年以上有期徒刑或者无期徒刑三档法定刑。"
     scopeNote := "末句明示特别法优先适用；各档附加罚金或没收财产依刑法第266条同步适用。" },
   [.upToThreeYearsDetentionOrControl, .threeToTenYears, .tenYearsOrMoreOrLife]⟩

@[legal_model] def fraudCustodialTierTerms :
    LegalModel.EnumerationMapping fraudCustodialTiers where
  entries := [
    ("处三年以下有期徒刑、拘役或者管制，并处或者单处罚金", [.upToThreeYearsDetentionOrControl]),
    ("处三年以上十年以下有期徒刑，并处罚金", [.threeToTenYears]),
    ("处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产", [.tenYearsOrMoreOrLife])]

/-- 法释〔2011〕7号第 1 条第 1 款规定的全国诈骗数额幅度与固定上限起点（人民币分）：
- “数额较大”省级选定幅度：`[300_000, 1_000_000]` 分（3,000 元至 10,000 元以上）；
- “数额巨大”省级选定幅度：`[3_000_000, 10_000_000]` 分（3 万元至 10 万元以上）；
- “数额特别巨大”全国统一固定标准：`50_000_000` 分（50 万元以上，不设地方浮动区间）。 -/
@[legal_model] def fraudNationalAmountBandsFen :
    LegalModel ((Nat × Nat) × (Nat × Nat) × Nat) :=
  ⟨{ source := ⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 1, "1"⟩,
        "诈骗公私财物价值三千元至一万元以上、三万元至十万元以上、五十万元以上的，应当分别认定为刑法第二百六十六条规定的“数额较大”、“数额巨大”、“数额特别巨大”。"⟩
     methods := [.literal]
     conclusion := "诈骗罪“数额较大”（3000元至1万元）与“数额巨大”（3万元至10万元）设省级选定幅度，“数额特别巨大”全国统一固定为50万元（50_000_000分）以上。"
     scopeNote := "返回三元组依次为数额较大上下限（分）、数额巨大上下限（分）及数额特别巨大全国固定起点（分）。"
     assumptions := ["金额统一以人民币整数分计（1元 = 100分，1万元 = 1_000_000分）。"] },
   ((300_000, 1_000_000), (3_000_000, 10_000_000), 50_000_000)⟩

/-- 各省、自治区、直辖市高级人民法院、人民检察院依解释第 1 条第 2 款确定的本地区诈骗罪执行数额标准（分）。 -/
@[legal_model] structure FraudRegionalStandard where
  largerFloorFen : Nat
  hugeFloorFen : Nat
  deriving DecidableEq, Repr

/-- 法释〔2011〕7号第 1 条第 2 款核验省级执行数额标准是否落入第 1 款授权幅度内：
`300_000 ≤ largerFloorFen ≤ 1_000_000` 且 `3_000_000 ≤ hugeFloorFen ≤ 10_000_000`。 -/
@[legal_model] def fraudRegionalStandardValid :
    LegalModel (FraudRegionalStandard → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 1, "2"⟩,
        "各省、自治区、直辖市高级人民法院、人民检察院可以结合本地区经济社会发展状况，在前款规定的数额幅度内，共同研究确定本地区执行的具体数额标准，报最高人民法院、最高人民检察院备案。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨fraudNationalAmountBandsFen.reading.source, .relatedProvision,
        "第1条第1款规定的3000元至1万元、3万元至10万元法定幅度及50万元全国统一标准。"⟩]
     conclusion := "省级高级法院与检察院确定的“数额较大”标准须在300_000至1_000_000分之间，“数额巨大”标准须在3_000_000至10_000_000分之间；“数额特别巨大”统一适用50_000_000分。"
     scopeNote := "仅校验地方执行标准是否处于第1条第1款法定幅度内，是否完成两高备案程序由外部核实。"
     assumptions := ["largerFloorFen 与 hugeFloorFen 均以人民币整数分计。"]
     externalFacts := ["案件管辖地省级两院共同确定并报两高备案的具体执行数额标准（分）。"] },
   fun s =>
     FactStatus.all [
       atLeastStatus 300_000 s.largerFloorFen,
       atLeastStatus s.largerFloorFen 1_000_000,
       atLeastStatus 3_000_000 s.hugeFloorFen,
       atLeastStatus s.hugeFloorFen 10_000_000]⟩

/-- 法释〔2011〕7号第 2 条第 1 款明列的五项诈骗酌情从严及第 2 款升档加重情形。 -/
@[legal_model, legal_non_action] inductive FraudAggravatingFactor where
  | massTelecomMediaBroadcast
  | disasterReliefMedicalFunds
  | disasterFundraisingPretext
  | vulnerableVictimProperty
  | victimSuicideDerangementOrSeriousResult
  deriving DecidableEq, Repr

@[legal_model] def fraudAggravatingFactors : LegalModel (List FraudAggravatingFactor) :=
  ⟨{ source := ⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 2, "1"⟩,
        "诈骗公私财物达到本解释第一条规定的数额标准，具有下列情形之一的，可以依照刑法第二百六十六条的规定酌情从严惩处："⟩
     methods := [.literal]
     supporting := [
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 2, "1.1"⟩,
        "（一）通过发送短信、拨打电话或者利用互联网、广播电视、报刊杂志等发布虚假信息，对不特定多数人实施诈骗的；"⟩,
        .relatedProvision, "第1项电信网络媒体对不特定多数人诈骗。"⟩,
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 2, "1.2"⟩,
        "（二）诈骗救灾、抢险、防汛、优抚、扶贫、移民、救济、医疗款物的；"⟩,
        .relatedProvision, "第2项诈骗特定民生救济医疗款物。"⟩,
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 2, "1.3"⟩,
        "（三）以赈灾募捐名义实施诈骗的；"⟩,
        .relatedProvision, "第3项以赈灾募捐名义诈骗。"⟩,
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 2, "1.4"⟩,
        "（四）诈骗残疾人、老年人或者丧失劳动能力人的财物的；"⟩,
        .relatedProvision, "第4项诈骗弱势群体财物。"⟩,
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 2, "1.5"⟩,
        "（五）造成被害人自杀、精神失常或者其他严重后果的。"⟩,
        .relatedProvision, "第5项造成被害人自杀、精神失常等严重后果。"⟩]
     conclusion := "五项法定加重情形既作为达标后的从严情节，亦与“接近数额巨大/数额特别巨大”组合触发解释第2条第2款升档。"
     scopeNote := "第2条第2款还将“属于诈骗集团首要分子”并列纳入升档触发情形。" },
   [.massTelecomMediaBroadcast, .disasterReliefMedicalFunds, .disasterFundraisingPretext,
    .vulnerableVictimProperty, .victimSuicideDerangementOrSeriousResult]⟩

@[legal_model] def fraudAggravatingFactorTerms :
    LegalModel.EnumerationMapping fraudAggravatingFactors where
  entries := [
    ("发送短信、拨打电话", [.massTelecomMediaBroadcast]),
    ("救灾、抢险、防汛", [.disasterReliefMedicalFunds]),
    ("赈灾募捐名义", [.disasterFundraisingPretext]),
    ("残疾人、老年人", [.vulnerableVictimProperty]),
    ("自杀、精神失常", [.victimSuicideDerangementOrSeriousResult])]

/-- 法释〔2011〕7号第 3 条明列的五项达到“数额较大”但认罪悔罪时可不起诉或免予刑事处罚情形。 -/
@[legal_model, legal_non_action] inductive FraudMinorExemptionGround where
  | statutoryLeniency
  | fullRestitutionBeforeFirstInstanceVerdict
  | noOrMinorShareAndNotPrincipal
  | victimForgiveness
  | otherMinorHarm
  deriving DecidableEq, Repr

@[legal_model] def fraudMinorExemptionGrounds : LegalModel (List FraudMinorExemptionGround) :=
  ⟨{ source := ⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 3, "1"⟩,
        "诈骗公私财物虽已达到本解释第一条规定的“数额较大”的标准，但具有下列情形之一，且行为人认罪、悔罪的，可以根据刑法第三十七条、刑事诉讼法第一百四十二条的规定不起诉或者免予刑事处罚："⟩
     methods := [.literal]
     supporting := [
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 3, "1.1"⟩,
        "（一）具有法定从宽处罚情节的；"⟩, .relatedProvision, "第1项法定从宽情节。"⟩,
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 3, "1.2"⟩,
        "（二）一审宣判前全部退赃、退赔的；"⟩, .relatedProvision, "第2项一审宣判前全部退赃退赔。"⟩,
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 3, "1.3"⟩,
        "（三）没有参与分赃或者获赃较少且不是主犯的；"⟩, .relatedProvision, "第3项未分赃或获赃较少且非主犯。"⟩,
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 3, "1.4"⟩,
        "（四）被害人谅解的；"⟩, .relatedProvision, "第4项被害人谅解。"⟩,
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 3, "1.5"⟩,
        "（五）其他情节轻微、危害不大的。"⟩, .relatedProvision, "第5项其他情节轻微危害不大。"⟩]
     conclusion := "五项从宽事由任一成立并叠加认罪悔罪，可对仅达“数额较大”档的诈骗行为适用不起诉或者免予刑事处罚。"
     scopeNote := "原文引用的2012年修正前刑事诉讼法第142条对应现行刑事诉讼法酌定不起诉条款。" },
   [.statutoryLeniency, .fullRestitutionBeforeFirstInstanceVerdict,
    .noOrMinorShareAndNotPrincipal, .victimForgiveness, .otherMinorHarm]⟩

@[legal_model] def fraudMinorExemptionGroundTerms :
    LegalModel.EnumerationMapping fraudMinorExemptionGrounds where
  entries := [
    ("具有法定从宽处罚情节", [.statutoryLeniency]),
    ("一审宣判前全部退赃、退赔", [.fullRestitutionBeforeFirstInstanceVerdict]),
    ("没有参与分赃或者获赃较少且不是主犯", [.noOrMinorShareAndNotPrincipal]),
    ("被害人谅解", [.victimForgiveness]),
    ("其他情节轻微、危害不大", [.otherMinorHarm])]

/-- 诈骗罪既遂案件综合核验事实（涵盖刑法第 266 条及法释〔2011〕7号第 1—4 条）。 -/
@[legal_model] structure FraudCase where
  regionalStandard : FraudRegionalStandard
  deceptiveConductAndIllegalPossessionPurpose : FactStatus
  specialStatuteOverridesArt266 : FactStatus
  targetsCloseRelativeProperty : FactStatus
  closeRelativeForgiveness : FactStatus
  strictlyNecessaryToProsecuteRelative : FactStatus
  completedFraudFen : Nat
  approachesHugeStandard : FactStatus
  approachesEspeciallyHugeStandard : FactStatus
  aggravatingFactor : FraudAggravatingFactor → FactStatus
  isFraudSyndicateRingleader : FactStatus
  confessesAndRepents : FactStatus
  minorExemptionGround : FraudMinorExemptionGround → FactStatus

/-- 法释〔2011〕7号第 2 条第 2 款“其他严重情节”与“其他特别严重情节”升档情节判定：
诈骗数额接近“数额巨大”或“数额特别巨大”标准，并具有第 2 条第 1 款五项情形之一或属于诈骗集团首要分子的，
分别认定为“其他严重情节”、“其他特别严重情节”。 -/
@[legal_model] def fraudEscalationPlotQualifies :
    LegalModel (FraudCase → FactStatus × FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 2, "2"⟩,
        "诈骗数额接近本解释第一条规定的“数额巨大”、“数额特别巨大”的标准，并具有前款规定的情形之一或者属于诈骗集团首要分子的，应当分别认定为刑法第二百六十六条规定的“其他严重情节”、“其他特别严重情节”。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨fraudAggravatingFactors.reading.source, .relatedProvision, "第2条第1款五项加重情形。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 26, "1"⟩,
        "组织、领导犯罪集团进行犯罪活动的或者在共同犯罪中起主要作用的，是主犯。"⟩,
        .companionNorm, "刑法第26条犯罪集团组织领导者规定。"⟩]
     conclusion := "具备第2条第1款五项情形之一或系诈骗集团首要分子时，数额接近数额巨大认定为其他严重情节，接近数额特别巨大认定为其他特别严重情节。"
     scopeNote := "法释〔2011〕7号未在全国文本中固定“接近”的单一百分比（不同于敲诈勒索解释第4条明文80%），故由外部依本省细则核定后以三值事实输入。"
     externalFacts := ["诈骗数额是否达到本地区“接近数额巨大/特别巨大”认定标准、五项加重情节与诈骗集团首要分子身份。"] },
   fun c =>
     let hasFactorOrRingleader :=
       c.isFraudSyndicateRingleader.or
         ((c.aggravatingFactor .massTelecomMediaBroadcast).or
           ((c.aggravatingFactor .disasterReliefMedicalFunds).or
             ((c.aggravatingFactor .disasterFundraisingPretext).or
               ((c.aggravatingFactor .vulnerableVictimProperty).or
                 (c.aggravatingFactor .victimSuicideDerangementOrSeriousResult)))))
     (c.approachesHugeStandard.and hasFactorOrRingleader,
      c.approachesEspeciallyHugeStandard.and hasFactorOrRingleader)⟩

/-- 法释〔2011〕7号第 4 条第 1 款诈骗近亲属财物获谅解不按犯罪处理门禁：
诈骗近亲属财物、获得近亲属谅解，且不存在第 4 条第 2 款“确有追究刑事责任必要”的例外情形时，不按犯罪处理。 -/
@[legal_model] def fraudCloseRelativeSafeHarbor :
    LegalModel (FraudCase → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 4, "1"⟩,
        "诈骗近亲属的财物，近亲属谅解的，一般可不按犯罪处理。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 4, "2"⟩,
        "诈骗近亲属的财物，确有追究刑事责任必要的，具体处理也应酌情从宽。"⟩,
        .relatedProvision, "第4条第2款确有追究刑事责任必要时的追诉保留与从宽规则。"⟩]
     conclusion := "对象系近亲属财物、近亲属予以谅解且经核排除确有追究刑事责任必要时，触发第4条第1款不按犯罪处理出罪门禁。"
     scopeNote := "若未获近亲属谅解或确有追究刑事责任必要，则不阻却定罪，转入第4条第2款酌情从宽考量。"
     externalFacts := ["被害人是否属于近亲属、是否出具真实谅解及是否存在确有追究刑事责任必要的情形。"] },
   fun c =>
     FactStatus.all [
       c.targetsCloseRelativeProperty,
       c.closeRelativeForgiveness,
       c.strictlyNecessaryToProsecuteRelative.not]⟩

/-- 法释〔2011〕7号第 4 条第 2 款诈骗近亲属财物确有追究刑事责任必要时的酌情从宽资格。 -/
@[legal_model] def fraudCloseRelativeLeniency :
    LegalModel (FraudCase → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 4, "2"⟩,
        "诈骗近亲属的财物，确有追究刑事责任必要的，具体处理也应酌情从宽。"⟩
     methods := [.literal]
     supporting := [
       ⟨fraudCloseRelativeSafeHarbor.reading.source, .relatedProvision, "第4条第1款近亲属谅解一般出罪规则。"⟩]
     conclusion := "诈骗近亲属财物且确有追究刑事责任必要时，虽不适用第1款出罪，但法定应当酌情从宽处理。"
     scopeNote := "核定第4条第2款酌情从宽适用前提，具体从宽幅度由审判机关裁量。"
     externalFacts := ["诈骗对象是否系近亲属财物及是否确有追究刑事责任必要。"] },
   fun c => c.targetsCloseRelativeProperty.and c.strictlyNecessaryToProsecuteRelative⟩

/-- 刑法第 266 条 × 法释〔2011〕7号第 1、2、4 条既遂诈骗定罪与三档法定刑核定模型：
- 消极排除：若触发刑法第 266 条末句“本法另有规定的，依照规定”（如金融诈骗、集资诈骗、合同诈骗等特别法条优先），
  或触发解释第 4 条第 1 款近亲属谅解出罪门禁，则不按刑法第 266 条普通诈骗罪定罪处罚；
- 第一档（`≤ 36` 个月 + 罚金）：达到本地区“数额较大”标准（`largerFloorFen ≤ completedFraudFen`）；
- 第二档（`36—120` 个月 + 罚金）：达到本地区“数额巨大”标准（`hugeFloorFen ≤ completedFraudFen`），
  或符合解释第 2 条第 2 款“其他严重情节”；
- 第三档（`≥ 120` 个月或无期徒刑 + 罚金或没收财产）：达到全国统一固定标准 `50_000_000` 分（50 万元），
  或符合解释第 2 条第 2 款“其他特别严重情节”。 -/
@[legal_model] def art266CompletedFraudSentencing :
    LegalModel (FraudCase → FactStatus × Option FraudCustodialTier) :=
  ⟨{ source := fraudCustodialTiers.reading.source
     methods := [.literal, .systematic]
     supporting := [
       ⟨fraudNationalAmountBandsFen.reading.source, .authoritativeInterpretation,
        "解释第1条第1款三档数额标准（含50万元全国固定特别巨大门槛）。"⟩,
       ⟨fraudRegionalStandardValid.reading.source, .authoritativeInterpretation,
        "解释第1条第2款省级执行标准合法幅度。"⟩,
       ⟨fraudEscalationPlotQualifies.reading.source, .authoritativeInterpretation,
        "解释第2条第2款接近数额巨大/特别巨大叠加五项情形或集团首要分子升档。"⟩,
       ⟨fraudCloseRelativeSafeHarbor.reading.source, .authoritativeInterpretation,
        "解释第4条第1款近亲属谅解不按犯罪处理门禁。"⟩]
     conclusion := "省级标准合法、具备诈骗行为与非法占有目的、无特别法排斥且非近亲属谅解出罪时，按较大、巨大/严重、50万元特别巨大/特别严重核定刑法第266条三档主刑。"
     scopeNote := "未遂案件适用解释第5条专门门禁，既遂与未遂并存案件再经解释第6条合并核定。"
     assumptions := ["completedFraudFen 与省级数额标准均以人民币整数分计。"]
     externalFacts := ["省级执行标准（分）、诈骗既遂数额（分）、特别法竞合排斥、近亲属谅解及第2条第2款升档要件。"] },
   fun c =>
     let validStd := fraudRegionalStandardValid.expected c.regionalStandard
     let base := FactStatus.all [
       validStd,
       c.deceptiveConductAndIllegalPossessionPurpose,
       c.specialStatuteOverridesArt266.not,
       (fraudCloseRelativeSafeHarbor.expected c).not]
     let (otherSerious, otherEspSerious) := fraudEscalationPlotQualifies.expected c
     let tier3 := (atLeastStatus 50_000_000 c.completedFraudFen).or otherEspSerious
     let tier2 := (atLeastStatus c.regionalStandard.hugeFloorFen c.completedFraudFen).or otherSerious
     let tier1 := (atLeastStatus c.regionalStandard.largerFloorFen c.completedFraudFen).or (tier2.or tier3)
     let liab := base.and tier1
     match liab with
     | .established =>
       match tier3, tier2 with
       | .established, _ => (.established, some .tenYearsOrMoreOrLife)
       | .negated, .established => (.established, some .threeToTenYears)
       | .negated, .negated => (.established, some .upToThreeYearsDetentionOrControl)
       | _, _ => (.established, none)
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)⟩

/-- 法释〔2011〕7号第 3 条不起诉或者免予刑事处罚资格核定：
仅适用于已达“数额较大”基本档（未升入“数额巨大/其他严重情节”或更高档）、行为人认罪悔罪且具五项从宽情形之一的案件。 -/
@[legal_model] def fraudMinorNonProsecutionEligible :
    LegalModel (FraudCase → FactStatus) :=
  ⟨{ source := fraudMinorExemptionGrounds.reading.source
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 37, "1"⟩,
        "对于犯罪情节轻微不需要判处刑罚的，可以免予刑事处罚，但是可以根据案件的不同情况，予以训诫或者责令具结悔过、赔礼道歉、赔偿损失，或者由主管部门予以行政处罚或者行政处分。"⟩,
        .companionNorm, "刑法第37条犯罪情节轻微免予刑事处罚规定。"⟩,
       ⟨fraudCustodialTiers.reading.source, .relatedProvision, "刑法第266条数额较大基本档定位。"⟩]
     conclusion := "构成诈骗罪基本档（数额较大且排除巨大/严重及以上升档）、行为人认罪悔罪并具解释第3条五项情形之一时，具备不起诉或免予刑事处罚法定资格。"
     scopeNote := "解释第3条为“可以”裁量规范，本模型核定其法定触发资格，不替代检法机关是否不起诉或免罚的个案裁量。"
     externalFacts := ["行为人是否认罪悔罪、是否在一审宣判前全部退赃退赔及其他第3条列举情节。"] },
   fun c =>
     let inBasicTier :=
       match art266CompletedFraudSentencing.expected c with
       | (.established, some .upToThreeYearsDetentionOrControl) => FactStatus.established
       | (.established, none) => .undetermined
       | (.undetermined, _) => .undetermined
       | _ => .negated
     let anyGround :=
       (c.minorExemptionGround .statutoryLeniency).or
         ((c.minorExemptionGround .fullRestitutionBeforeFirstInstanceVerdict).or
           ((c.minorExemptionGround .noOrMinorShareAndNotPrincipal).or
             ((c.minorExemptionGround .victimForgiveness).or
               (c.minorExemptionGround .otherMinorHarm))))
     FactStatus.all [inBasicTier, c.confessesAndRepents, anyGround]⟩

/-- 诈骗未遂案件核验事实（法释〔2011〕7号第 5 条第 1—3 款）。 -/
@[legal_model] structure FraudAttemptCase where
  regionalStandard : FraudRegionalStandard
  attemptedDeceptiveConductAndPossessionPurpose : FactStatus
  specialStatuteOverridesArt266 : FactStatus
  closeRelativeForgivenSafeHarbor : FactStatus
  targetFraudFen : Nat
  otherSeriousPlot : FactStatus
  otherEspeciallySeriousPlot : FactStatus
  massTelecomToUnspecifiedPublic : FactStatus
  fraudMessageCount : Nat
  fraudCallPersonCount : Nat
  heinousMeansSeriousHarm : FactStatus
  especiallyHeinousMeansEspeciallySeriousHarm : FactStatus

/-- 法释〔2011〕7号第 5 条第 1—3 款诈骗未遂定罪追诉门禁与基准量刑档位模型：
- 第 1 款：诈骗未遂仅在“以数额巨大的财物为诈骗目标”（`hugeFloorFen ≤ targetFraudFen`）或者具有“其他严重情节”（含特别严重情节）时定罪处罚；仅以“数额较大”为目标且无严重情节的未遂不定罪；
- 第 2 款：利用发送短信、拨打电话、互联网等电信技术手段对不特定多数人实施诈骗，数额难以查证，但发送诈骗信息 `5,000` 条以上、拨打诈骗电话 `500` 人次以上或诈骗手段恶劣危害严重的，认定为“其他严重情节”（基准档对应 `3—10` 年，同时适用刑法第 23 条第 2 款未遂犯从宽规定）；
- 第 3 款：电信诈骗信息条数或电话人次达到第 2 款第 1、2 项标准 **10 倍以上**（即 `50,000` 条以上或 `5,000` 人次以上），或手段特别恶劣危害特别严重，或以“数额特别巨大”（`50_000_000` 分）财物为诈骗目标的，基准档对应“数额特别巨大或者有其他特别严重情节”（`10` 年以上或无期，同时适用刑法第 23 条第 2 款）。 -/
@[legal_model] def art266AttemptedFraudSentencing :
    LegalModel (FraudAttemptCase → FactStatus × Option FraudCustodialTier) :=
  ⟨{ source := ⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 5, "1"⟩,
        "诈骗未遂，以数额巨大的财物为诈骗目标的，或者具有其他严重情节的，应当定罪处罚。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 5, "2"⟩,
        "利用发送短信、拨打电话、互联网等电信技术手段对不特定多数人实施诈骗，诈骗数额难以查证，但具有下列情形之一的，应当认定为刑法第二百六十六条规定的“其他严重情节”，以诈骗罪（未遂）定罪处罚："⟩,
        .relatedProvision, "第5条第2款电信网络诈骗未遂按其他严重情节定罪门禁。"⟩,
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 5, "2.1"⟩,
        "（一）发送诈骗信息五千条以上的；"⟩,
        .relatedProvision, "第5条第2款第1项5000条诈骗信息标准。"⟩,
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 5, "2.2"⟩,
        "（二）拨打诈骗电话五百人次以上的；"⟩,
        .relatedProvision, "第5条第2款第2项500人次诈骗电话标准。"⟩,
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 5, "2.3"⟩,
        "（三）诈骗手段恶劣、危害严重的。"⟩,
        .relatedProvision, "第5条第2款第3项手段恶劣危害严重。"⟩,
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 5, "3"⟩,
        "实施前款规定行为，数量达到前款第（一）、（二）项规定标准十倍以上的，或者诈骗手段特别恶劣、危害特别严重的，应当认定为刑法第二百六十六条规定的“其他特别严重情节”，以诈骗罪（未遂）定罪处罚。"⟩,
        .relatedProvision, "第5条第3款十倍数量（5万条信息/5千人次电话）或特别恶劣升入其他特别严重情节。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 23, "2"⟩,
        "对于未遂犯，可以比照既遂犯从轻或者减轻处罚。"⟩,
        .companionNorm, "刑法第23条第2款未遂犯比照既遂犯从轻或减轻处罚。"⟩,
       ⟨fraudCustodialTiers.reading.source, .relatedProvision, "所对应的刑法第266条基准法定刑档位。"⟩]
     conclusion := "诈骗未遂须目标达数额巨大（或特别巨大）或具其他严重/特别严重情节（含电信群发5000条信息/500人次电话，达10倍即50000条/5000人次升入特别严重基准档）方予追诉。"
     scopeNote := "输出档位为未遂所对应的刑法第266条基准法定刑幅度，宣告刑另依刑法第23条第2款决定是否从轻或者减轻。"
     assumptions := ["targetFraudFen 以人民币整数分计，fraudMessageCount 与 fraudCallPersonCount 以自然数条数/人次计。"]
     externalFacts := ["已着手诈骗而未得逞事实、明确指向的诈骗目标数额（分）、电信群发信息条数及拨打电话人次。"] },
   fun c =>
     let validStd := fraudRegionalStandardValid.expected c.regionalStandard
     let base := FactStatus.all [
       validStd,
       c.attemptedDeceptiveConductAndPossessionPurpose,
       c.specialStatuteOverridesArt266.not,
       c.closeRelativeForgivenSafeHarbor.not]
     let telecomTier3 :=
       c.massTelecomToUnspecifiedPublic.and
         ((atLeastStatus (10 * 5000) c.fraudMessageCount).or
           ((atLeastStatus (10 * 500) c.fraudCallPersonCount).or
             c.especiallyHeinousMeansEspeciallySeriousHarm))
     let telecomTier2 :=
       c.massTelecomToUnspecifiedPublic.and
         ((atLeastStatus 5000 c.fraudMessageCount).or
           ((atLeastStatus 500 c.fraudCallPersonCount).or
             c.heinousMeansSeriousHarm))
     let tier3 :=
       (atLeastStatus 50_000_000 c.targetFraudFen).or
         (c.otherEspeciallySeriousPlot.or telecomTier3)
     let tier2 :=
       (atLeastStatus c.regionalStandard.hugeFloorFen c.targetFraudFen).or
         (c.otherSeriousPlot.or (telecomTier2.or tier3))
     let liab := base.and tier2
     match liab with
     | .established =>
       match tier3 with
       | .established => (.established, some .tenYearsOrMoreOrLife)
       | .negated => (.established, some .threeToTenYears)
       | .undetermined => (.established, none)
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)⟩

/-- 法释〔2011〕7号第 6 条既遂与未遂并存案件的定罪处罚形态。 -/
@[legal_model, legal_non_action] inductive FraudCompletionMode where
  | completed
  | attempted
  deriving DecidableEq, Repr

@[legal_model] def fraudCompletionModes : LegalModel (List FraudCompletionMode) :=
  ⟨{ source := ⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 6, "1"⟩,
        "诈骗既有既遂，又有未遂，分别达到不同量刑幅度的，依照处罚较重的规定处罚；达到同一量刑幅度的，以诈骗罪既遂处罚。"⟩
     methods := [.literal]
     conclusion := "既遂与未遂并存时，适用形态划分为按既遂处罚或按较重幅度的未遂规定处罚两类。"
     scopeNote := "仅当未遂单独达到高于既遂的基准量刑幅度时，方按未遂所对应的较重幅度并结合未遂从宽规则处理。" },
   [.completed, .attempted]⟩

@[legal_model] def fraudCompletionModeTerms :
    LegalModel.EnumerationMapping fraudCompletionModes where
  entries := [("既遂", [.completed]), ("未遂", [.attempted])]

/-- 法释〔2011〕7号第 6 条既遂与未遂并存量刑幅度择一规则：
分别达到不同量刑幅度的，依照处罚较重的规定处罚；达到同一量刑幅度的，以诈骗罪既遂处罚。 -/
@[legal_model] def fraudMixedCompletionResolution :
    LegalModel (FraudCustodialTier → FraudCustodialTier → FraudCustodialTier × FraudCompletionMode) :=
  ⟨{ source := fraudCompletionModes.reading.source
     methods := [.literal, .systematic]
     supporting := [
       ⟨fraudCustodialTiers.reading.source, .relatedProvision, "刑法第266条三档量刑幅度轻重顺序。"⟩]
     conclusion := "未遂幅度严格重于既遂幅度时适用较重的未遂幅度；既遂幅度重于或等于未遂幅度时一律以诈骗罪既遂及既遂幅度处罚。"
     scopeNote := "输入分别为已核定的既遂量刑幅度与未遂基准量刑幅度；按未遂较重幅度处罚时的具体宣告刑仍受刑法第23条第2款约束。"
     externalFacts := ["同一案件中分别核实的诈骗既遂部分对应档位与诈骗未遂部分对应基准档位。"] },
   fun completedTier attemptedTier =>
     match completedTier, attemptedTier with
     | .upToThreeYearsDetentionOrControl, .threeToTenYears => (.threeToTenYears, .attempted)
     | .upToThreeYearsDetentionOrControl, .tenYearsOrMoreOrLife => (.tenYearsOrMoreOrLife, .attempted)
     | .threeToTenYears, .tenYearsOrMoreOrLife => (.tenYearsOrMoreOrLife, .attempted)
     | cTier, _ => (cTier, .completed)⟩

/-- 法释〔2011〕7号第 7 条明知他人实施诈骗犯罪而提供帮助的六类明列方式。 -/
@[legal_model, legal_non_action] inductive FraudAssistanceKind where
  | creditCard
  | simCard
  | commTool
  | commTransmissionChannel
  | networkTechSupport
  | feeSettlement
  deriving DecidableEq, Repr

@[legal_model] def fraudAssistanceKinds : LegalModel (List FraudAssistanceKind) :=
  ⟨{ source := ⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 7, "1"⟩,
        "明知他人实施诈骗犯罪，为其提供信用卡、手机卡、通讯工具、通讯传输通道、网络技术支持、费用结算等帮助的，以共同犯罪论处。"⟩
     methods := [.literal]
     conclusion := "解释第7条明列信用卡、手机卡、通讯工具、通讯传输通道、网络技术支持、费用结算六类典型诈骗帮助行为。"
     scopeNote := "条文“等帮助”保留其他同质实质帮助方式的开放事实核定。" },
   [.creditCard, .simCard, .commTool, .commTransmissionChannel, .networkTechSupport, .feeSettlement]⟩

@[legal_model] def fraudAssistanceKindTerms :
    LegalModel.EnumerationMapping fraudAssistanceKinds where
  entries := [
    ("信用卡", [.creditCard]),
    ("手机卡", [.simCard]),
    ("通讯工具", [.commTool]),
    ("通讯传输通道", [.commTransmissionChannel]),
    ("网络技术支持", [.networkTechSupport]),
    ("费用结算", [.feeSettlement])]

/-- 法释〔2011〕7号第 7 条诈骗共同犯罪帮助人核验事实。 -/
@[legal_model] structure FraudAssistanceCase where
  principalCommitsFraudCrime : FactStatus
  knowsPrincipalCommitsFraud : FactStatus
  providedAssistance : FraudAssistanceKind → FactStatus
  otherSubstantiveAssistance : FactStatus

/-- 法释〔2011〕7号第 7 条明知他人实施诈骗犯罪提供帮助以共同犯罪论处模型。 -/
@[legal_model] def fraudKnowingAssistanceAccomplice :
    LegalModel (FraudAssistanceCase → FactStatus) :=
  ⟨{ source := fraudAssistanceKinds.reading.source
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 25, "1"⟩,
        "共同犯罪是指二人以上共同故意犯罪。"⟩,
        .companionNorm, "刑法第25条第1款共同犯罪一般规定。"⟩]
     conclusion := "他人实施诈骗犯罪成立、行为人主观明知且提供信用卡、手机卡、通讯工具、通讯传输通道、网络技术支持、费用结算等帮助之一的，以诈骗罪共犯论处。"
     scopeNote := "同时触犯帮助信息网络犯罪活动罪（第287条之二）或掩饰、隐瞒犯罪所得罪（第312条）的竞合关系由外部另核。"
     externalFacts := ["正犯实施诈骗犯罪事实、帮助人主观明知证据及六类明列或其他实质帮助行为。"] },
   fun c =>
     let anyHelp :=
       (c.providedAssistance .creditCard).or
         ((c.providedAssistance .simCard).or
           ((c.providedAssistance .commTool).or
             ((c.providedAssistance .commTransmissionChannel).or
               ((c.providedAssistance .networkTechSupport).or
                 ((c.providedAssistance .feeSettlement).or c.otherSubstantiveAssistance)))))
     FactStatus.all [c.principalCommitsFraudCrime, c.knowsPrincipalCommitsFraud, anyHelp]⟩

/-- 刑法第 279 条第 1 款招摇撞骗罪两档法定主刑结构（最高刑为十年有期徒刑，无财产刑）。 -/
@[legal_model, legal_non_action] inductive Art279CustodialTier where
  | upToThreeYears
  | threeToTenYears
  deriving DecidableEq, Repr

@[legal_model] def art279CustodialTiers : LegalModel (List Art279CustodialTier) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 279, "1"⟩,
        "冒充国家机关工作人员招摇撞骗的，处三年以下有期徒刑、拘役、管制或者剥夺政治权利；情节严重的，处三年以上十年以下有期徒刑。"⟩
     methods := [.literal]
     conclusion := "招摇撞骗罪分为三年以下有期徒刑/拘役/管制/剥夺政治权利与情节严重三年以上十年以下有期徒刑两档，无十年以上档且无罚金刑。"
     scopeNote := "第279条第2款冒充人民警察招摇撞骗的依照第1款从重处罚。" },
   [.upToThreeYears, .threeToTenYears]⟩

@[legal_model] def art279CustodialTierTerms :
    LegalModel.EnumerationMapping art279CustodialTiers where
  entries := [
    ("处三年以下有期徒刑、拘役、管制或者剥夺政治权利", [.upToThreeYears]),
    ("处三年以上十年以下有期徒刑", [.threeToTenYears])]

/-- 法释〔2011〕7号第 8 条冒充国家机关工作人员诈骗想象竞合择一重罪的候选罪名。 -/
@[legal_model, legal_non_action] inductive FraudCompetitionCharge where
  | fraudArt266
  | bluffAndSwindleArt279
  deriving DecidableEq, Repr

@[legal_model] def fraudCompetitionCharges : LegalModel (List FraudCompetitionCharge) :=
  ⟨{ source := ⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 8, "1"⟩,
        "冒充国家机关工作人员进行诈骗，同时构成诈骗罪和招摇撞骗罪的，依照处罚较重的规定定罪处罚。"⟩
     methods := [.literal]
     conclusion := "冒充国家机关工作人员诈骗同时构成两罪时，在诈骗罪与招摇撞骗罪之间择一处罚较重规定定罪处罚。"
     scopeNote := "若未达诈骗罪入罪门槛而仅构成招摇撞骗罪，则直接适用刑法第279条，不属于本条两罪同时构成竞合。" },
   [.fraudArt266, .bluffAndSwindleArt279]⟩

@[legal_model] def fraudCompetitionChargeTerms :
    LegalModel.EnumerationMapping fraudCompetitionCharges where
  entries := [
    ("诈骗罪", [.fraudArt266]),
    ("招摇撞骗罪", [.bluffAndSwindleArt279])]

/-- 法释〔2011〕7号第 8 条冒充国家机关工作人员进行诈骗两罪竞合核验事实。 -/
@[legal_model] structure FraudImpersonationCompetitionCase where
  impersonatesStateOrganPersonnel : FactStatus
  art279SeriousPlot : FactStatus
  fraudCase : FraudCase

/-- 法释〔2011〕7号第 8 条同时构成诈骗罪和招摇撞骗罪时依照处罚较重规定定罪处罚模型：
- 当诈骗罪达到第三档（10 年以上或无期）时，恒重于招摇撞骗罪最高档（3—10 年），定诈骗罪；
- 当诈骗罪处第一档（3 年以下 + 罚金）而招摇撞骗罪达“情节严重”（3—10 年）时，招摇撞骗罪主刑幅度更重，定招摇撞骗罪；
- 当两罪处于同一自由刑幅度（同为 3 年以下或同为 3—10 年），或诈骗罪主刑幅度更高（3—10 年对 3 年以下）时，诈骗罪并处/单处附加财产刑而法定刑更重，定诈骗罪。 -/
@[legal_model] def fraudImpersonationCompetition :
    LegalModel (FraudImpersonationCompetitionCase → FactStatus × Option FraudCompetitionCharge) :=
  ⟨{ source := fraudCompetitionCharges.reading.source
     methods := [.literal, .systematic]
     supporting := [
       ⟨fraudCustodialTiers.reading.source, .relatedProvision, "刑法第266条三档主刑及附加财产刑规定。"⟩,
       ⟨art279CustodialTiers.reading.source, .companionNorm, "刑法第279条第1款招摇撞骗罪两档主刑规定。"⟩]
     conclusion := "同时构成诈骗罪与招摇撞骗罪时，先比较法定自由刑档位高低，同一自由刑档位内具备附加财产刑的刑法第266条重于无财产刑的第279条第1款。"
     scopeNote := "仅处理同时构成两罪时的法定刑档位择一；涉及刑法第279条第2款冒充人民警察同档从重的特殊裁量由外部另核。"
     assumptions := ["同一自由刑幅度内按附加罚金刑有无比较法定刑轻重（刑法第266条含罚金，第279条第1款不含罚金）。"]
     externalFacts := ["冒充国家机关工作人员招摇撞骗事实、招摇撞骗是否达情节严重及诈骗罪事实。"] },
   fun c =>
     let (fraudLiab, fraudTier?) := art266CompletedFraudSentencing.expected c.fraudCase
     let bothConstituted := c.impersonatesStateOrganPersonnel.and fraudLiab
     match bothConstituted with
     | .established =>
       match fraudTier?, c.art279SeriousPlot with
       | some .tenYearsOrMoreOrLife, _ => (.established, some .fraudArt266)
       | some .threeToTenYears, .established => (.established, some .fraudArt266)
       | some .threeToTenYears, .negated => (.established, some .fraudArt266)
       | some .upToThreeYearsDetentionOrControl, .established => (.established, some .bluffAndSwindleArt279)
       | some .upToThreeYearsDetentionOrControl, .negated => (.established, some .fraudArt266)
       | _, _ => (.established, none)
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)⟩

/-- 法释〔2011〕7号第 9 条查封、扣押、冻结在案诈骗财物及其孳息的两类发还方式。 -/
@[legal_model, legal_non_action] inductive FraudSeizedReturnMode where
  | clearOwnershipDirectReturn
  | unclearOwnershipProportionalDeductingRefunded
  deriving DecidableEq, Repr

@[legal_model] def fraudSeizedReturnModes : LegalModel (List FraudSeizedReturnMode) :=
  ⟨{ source := ⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 9, "1"⟩,
        "案发后查封、扣押、冻结在案的诈骗财物及其孳息，权属明确的，应当发还被害人；权属不明确的，可按被骗款物占查封、扣押、冻结在案的财物及其孳息总额的比例发还被害人，但已获退赔的应予扣除。"⟩
     methods := [.literal]
     conclusion := "在案诈骗财物及其孳息按权属是否明确划分为直接发还与按比例发还并扣除已获退赔两类方式。"
     scopeNote := "按比例发还须先行扣除被害人已获退赔数额，防止重复受偿。" },
   [.clearOwnershipDirectReturn, .unclearOwnershipProportionalDeductingRefunded]⟩

@[legal_model] def fraudSeizedReturnModeTerms :
    LegalModel.EnumerationMapping fraudSeizedReturnModes where
  entries := [
    ("权属明确的", [.clearOwnershipDirectReturn]),
    ("权属不明确的", [.unclearOwnershipProportionalDeductingRefunded])]

/-- 法释〔2011〕7号第 9 条在案诈骗财物及其孳息发还方式判定规则。 -/
@[legal_model] def fraudSeizedReturnRule :
    LegalModel (FactStatus → FactStatus → Option FraudSeizedReturnMode) :=
  ⟨{ source := fraudSeizedReturnModes.reading.source
     methods := [.literal]
     conclusion := "存在查封、扣押、冻结在案诈骗财物及孳息时，权属明确直接发还，权属不明确按比例发还并扣除已获退赔。"
     scopeNote := "在案财物未查实或权属状态未查明时返回 none。"
     externalFacts := ["是否有查封扣押冻结在案的诈骗财物及其孳息、权属是否明确。"] },
   fun seizedInCase ownershipClear =>
     match seizedInCase, ownershipClear with
     | .established, .established => some .clearOwnershipDirectReturn
     | .established, .negated => some .unclearOwnershipProportionalDeductingRefunded
     | _, _ => none⟩

/-- 法释〔2011〕7号第 10 条第 1 款诈骗财物用于清偿债务或转让他人时应当依法追缴的四项法定情形。 -/
@[legal_model, legal_non_action] inductive FraudClawbackGround where
  | recipientKnewFraudProceeds
  | gratuitousAcquisition
  | manifestlyBelowMarketPrice
  | arisingFromIllegalDebtOrCrime
  deriving DecidableEq, Repr

@[legal_model] def fraudClawbackGrounds : LegalModel (List FraudClawbackGround) :=
  ⟨{ source := ⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 10, "1"⟩,
        "行为人已将诈骗财物用于清偿债务或者转让给他人，具有下列情形之一的，应当依法追缴："⟩
     methods := [.literal]
     supporting := [
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 10, "1.1"⟩,
        "（一）对方明知是诈骗财物而收取的；"⟩, .relatedProvision, "第1项对方明知收取。"⟩,
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 10, "1.2"⟩,
        "（二）对方无偿取得诈骗财物的；"⟩, .relatedProvision, "第2项对方无偿取得。"⟩,
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 10, "1.3"⟩,
        "（三）对方以明显低于市场的价格取得诈骗财物的；"⟩, .relatedProvision, "第3项明显低于市场价取得。"⟩,
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 10, "1.4"⟩,
        "（四）对方取得诈骗财物系源于非法债务或者违法犯罪活动的。"⟩, .relatedProvision, "第4项源于非法债务或违法犯罪活动。"⟩]
     conclusion := "行为人将诈骗财物清偿债务或转让他人且具四项恶意、无偿、明显低价或非法原因之一的，应当依法追缴。"
     scopeNote := "第10条第2款明示他人善意取得诈骗财物的，不予追缴。" },
   [.recipientKnewFraudProceeds, .gratuitousAcquisition,
    .manifestlyBelowMarketPrice, .arisingFromIllegalDebtOrCrime]⟩

@[legal_model] def fraudClawbackGroundTerms :
    LegalModel.EnumerationMapping fraudClawbackGrounds where
  entries := [
    ("对方明知是诈骗财物而收取", [.recipientKnewFraudProceeds]),
    ("对方无偿取得诈骗财物", [.gratuitousAcquisition]),
    ("对方以明显低于市场的价格取得诈骗财物", [.manifestlyBelowMarketPrice]),
    ("对方取得诈骗财物系源于非法债务或者违法犯罪活动", [.arisingFromIllegalDebtOrCrime])]

/-- 法释〔2011〕7号第 10 条第 1、2 款涉案诈骗财物第三人追缴与善意取得阻却核验事实。 -/
@[legal_model] structure FraudTransferCase where
  usedToRepayDebtOrTransfer : FactStatus
  clawbackGround : FraudClawbackGround → FactStatus
  thirdPartyBonaFideAcquisition : FactStatus

/-- 法释〔2011〕7号第 10 条第 1、2 款第三人取得诈骗财物依法追缴模型（善意取得不予追缴）。 -/
@[legal_model] def fraudThirdPartyClawback :
    LegalModel (FraudTransferCase → FactStatus) :=
  ⟨{ source := fraudClawbackGrounds.reading.source
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.pending "fashi_2011_7" "最高人民法院、最高人民检察院关于办理诈骗刑事案件具体应用法律若干问题的解释", "2011-04-08", 10, "2"⟩,
        "他人善意取得诈骗财物的，不予追缴。"⟩,
        .relatedProvision, "第10条第2款第三人善意取得不予追缴规则。"⟩]
     conclusion := "诈骗财物用于清偿债务或转让他人、具备第10条第1款四项追缴事由之一且排除第三人善意取得时，应当依法追缴；善意取得成立则阻却追缴。"
     scopeNote := "善意取得的民法构成要件由外部结合民法典物权编核定后输入。"
     externalFacts := ["诈骗财物清偿债务或转让事实、四项追缴情形取证及受让人是否构成善意取得。"] },
   fun c =>
     let anyGround :=
       (c.clawbackGround .recipientKnewFraudProceeds).or
         ((c.clawbackGround .gratuitousAcquisition).or
           ((c.clawbackGround .manifestlyBelowMarketPrice).or
             (c.clawbackGround .arisingFromIllegalDebtOrCrime)))
     FactStatus.all [c.usedToRepayDebtOrTransfer, anyGround, c.thirdPartyBonaFideAcquisition.not]⟩

/-! ### 第一部分核心定理：第 266 条诈骗罪充要刻画、金额单调性与 ±1 分/条数精确边界 -/

/-- 法释〔2011〕7号第 1 条省级幅度合法性与全国固定 50 万元“数额特别巨大”门槛充要刻画定理。 -/
theorem fraudRegionalStandardValid_iff (s : FraudRegionalStandard) :
    fraudNationalAmountBandsFen.expected =
      ((300_000, 1_000_000), (3_000_000, 10_000_000), 50_000_000) ∧
    (fraudRegionalStandardValid.expected s = .established ↔
      300_000 ≤ s.largerFloorFen ∧ s.largerFloorFen ≤ 1_000_000 ∧
      3_000_000 ≤ s.hugeFloorFen ∧ s.hugeFloorFen ≤ 10_000_000) := by
  refine ⟨rfl, ?_⟩
  simp [fraudRegionalStandardValid, FactStatus.all, FactStatus.and_eq_established_iff,
    (atLeastStatus_iff _ _).1]

/-- 法释〔2011〕7号第 4 条第 1、2 款近亲属谅解出罪门禁与追诉从宽资格充要刻画定理。 -/
theorem fraudCloseRelativeSafeHarbor_iff (c : FraudCase) :
    (fraudCloseRelativeSafeHarbor.expected c = .established ↔
      c.targetsCloseRelativeProperty = .established ∧
      c.closeRelativeForgiveness = .established ∧
      c.strictlyNecessaryToProsecuteRelative = .negated) ∧
    (fraudCloseRelativeLeniency.expected c = .established ↔
      c.targetsCloseRelativeProperty = .established ∧
      c.strictlyNecessaryToProsecuteRelative = .established) := by
  simp [fraudCloseRelativeSafeHarbor, fraudCloseRelativeLeniency,
    FactStatus.all, FactStatus.and_eq_established_iff, (negative _).1]

/-- 刑法第 266 条 × 法释〔2011〕7号既遂诈骗罪定罪成立充要刻画定理。 -/
theorem art266CompletedFraud_liability_iff (c : FraudCase) :
    (art266CompletedFraudSentencing.expected c).1 = .established ↔
      fraudRegionalStandardValid.expected c.regionalStandard = .established ∧
      c.deceptiveConductAndIllegalPossessionPurpose = .established ∧
      c.specialStatuteOverridesArt266 = .negated ∧
      fraudCloseRelativeSafeHarbor.expected c = .negated ∧
      (c.regionalStandard.largerFloorFen ≤ c.completedFraudFen ∨
        c.regionalStandard.hugeFloorFen ≤ c.completedFraudFen ∨
        50_000_000 ≤ c.completedFraudFen ∨
        ((c.approachesHugeStandard = .established ∨
          c.approachesEspeciallyHugeStandard = .established) ∧
         (c.isFraudSyndicateRingleader = .established ∨
          ∃ f ∈ fraudAggravatingFactors.expected, c.aggravatingFactor f = .established))) := by
  simp only [art266CompletedFraudSentencing, fraudEscalationPlotQualifies,
    fraudAggravatingFactors, layered3_fst]
  simp [FactStatus.all, FactStatus.and_eq_established_iff, either,
    (negative _).1, (atLeastStatus_iff _ _).1]
  grind

/-- 刑法第 266 条 × 法释〔2011〕7号既遂诈骗罪第二档（3—10 年）与第三档（10 年以上或无期，50 万元全国固定线）升档充要定理。 -/
theorem art266CompletedFraud_tier_iff (c : FraudCase) :
    (art266CompletedFraudSentencing.expected c = (.established, some .tenYearsOrMoreOrLife) ↔
      (art266CompletedFraudSentencing.expected c).1 = .established ∧
      (50_000_000 ≤ c.completedFraudFen ∨
        (c.approachesEspeciallyHugeStandard = .established ∧
         (c.isFraudSyndicateRingleader = .established ∨
          ∃ f ∈ fraudAggravatingFactors.expected, c.aggravatingFactor f = .established)))) ∧
    (art266CompletedFraudSentencing.expected c = (.established, some .threeToTenYears) ↔
      (art266CompletedFraudSentencing.expected c).1 = .established ∧
      c.completedFraudFen < 50_000_000 ∧
      (fraudEscalationPlotQualifies.expected c).2 = .negated ∧
      (c.regionalStandard.hugeFloorFen ≤ c.completedFraudFen ∨
        (c.approachesHugeStandard = .established ∧
         (c.isFraudSyndicateRingleader = .established ∨
          ∃ f ∈ fraudAggravatingFactors.expected, c.aggravatingFactor f = .established)))) := by
  constructor
  · simp only [art266CompletedFraudSentencing, layered3_fst]
    rw [layered3_top_iff _ _ _ _ _ _ (by decide) (by decide)]
    simp [fraudEscalationPlotQualifies, fraudAggravatingFactors,
      FactStatus.and_eq_established_iff, either, (atLeastStatus_iff _ _).1]
  · simp only [art266CompletedFraudSentencing, layered3_fst]
    rw [layered3_mid_iff _ _ _ _ _ _ (by decide) (by decide)]
    simp only [either, neither, (atLeastStatus_iff _ _).1, (atLeastStatus_iff _ _).2]
    have hPlot1 : (fraudEscalationPlotQualifies.expected c).1 = .established ↔
        c.approachesHugeStandard = .established ∧
        (c.isFraudSyndicateRingleader = .established ∨
          ∃ f ∈ fraudAggravatingFactors.expected, c.aggravatingFactor f = .established) := by
      simp [fraudEscalationPlotQualifies, fraudAggravatingFactors,
        FactStatus.and_eq_established_iff, either]
    rw [hPlot1]
    grind

@[legal_auxiliary "将诈骗罪核定输出映射为严格递增的自然数刑档序，供金额单调性定理比较"]
def fraudSentencingRank : FactStatus × Option FraudCustodialTier → Nat
  | (.established, some .tenYearsOrMoreOrLife) => 4
  | (.established, some .threeToTenYears) => 3
  | (.established, some .upToThreeYearsDetentionOrControl) => 2
  | (.established, none) => 1
  | _ => 0

/-- 既遂诈骗数额单调性定理：其他案件事实固定且不存在高档位未决证据阻断时，诈骗数额（分）增加永不降低定罪状态与法定主刑档位。 -/
theorem art266CompletedFraud_monotonic_in_amount (c : FraudCase) (m n : Nat)
    (hmn : m ≤ n)
    (hEscDet : (fraudEscalationPlotQualifies.expected c).1 ≠ .undetermined ∧
               (fraudEscalationPlotQualifies.expected c).2 ≠ .undetermined) :
    fraudSentencingRank (art266CompletedFraudSentencing.expected { c with completedFraudFen := m }) ≤
    fraudSentencingRank (art266CompletedFraudSentencing.expected { c with completedFraudFen := n }) := by
  have hPlotEq : ∀ k, fraudEscalationPlotQualifies.expected { c with completedFraudFen := k } =
      fraudEscalationPlotQualifies.expected c := fun _ => rfl
  have hRelEq : ∀ k, fraudCloseRelativeSafeHarbor.expected { c with completedFraudFen := k } =
      fraudCloseRelativeSafeHarbor.expected c := fun _ => rfl
  rcases hPlot : fraudEscalationPlotQualifies.expected c with ⟨os1, os2⟩
  rw [hPlot] at hEscDet
  simp only [art266CompletedFraudSentencing, hPlotEq, hRelEq, hPlot]
  have ht3 := detStatusLe_or (detStatusLe_atLeast 50_000_000 m n hmn) (detStatusLe_refl os2 hEscDet.2)
  have ht2 := detStatusLe_or (detStatusLe_atLeast c.regionalStandard.hugeFloorFen m n hmn)
    (detStatusLe_refl os1 hEscDet.1)
  have ht1 := detStatusLe_or (detStatusLe_atLeast c.regionalStandard.largerFloorFen m n hmn)
    (detStatusLe_or ht2 ht3)
  exact layered3_rank_mono fraudSentencingRank
    .tenYearsOrMoreOrLife .threeToTenYears .upToThreeYearsDetentionOrControl
    ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩ _ _ _ _ _ _ _ ht1 ht2 ht3

/-- 法释〔2011〕7号第 5 条第 1—3 款诈骗未遂追诉门禁（含群发 `5,000` 条短信 / `500` 人次电话及 `10` 倍升档）充要刻画定理。 -/
theorem art266AttemptedFraud_sentencing_iff (c : FraudAttemptCase) :
    ((art266AttemptedFraudSentencing.expected c).1 = .established ↔
      fraudRegionalStandardValid.expected c.regionalStandard = .established ∧
      c.attemptedDeceptiveConductAndPossessionPurpose = .established ∧
      c.specialStatuteOverridesArt266 = .negated ∧
      c.closeRelativeForgivenSafeHarbor = .negated ∧
      (c.regionalStandard.hugeFloorFen ≤ c.targetFraudFen ∨
        50_000_000 ≤ c.targetFraudFen ∨
        c.otherSeriousPlot = .established ∨
        c.otherEspeciallySeriousPlot = .established ∨
        (c.massTelecomToUnspecifiedPublic = .established ∧
          (5000 ≤ c.fraudMessageCount ∨ 500 ≤ c.fraudCallPersonCount ∨
            c.heinousMeansSeriousHarm = .established ∨
            c.especiallyHeinousMeansEspeciallySeriousHarm = .established)))) ∧
    (art266AttemptedFraudSentencing.expected c = (.established, some .tenYearsOrMoreOrLife) ↔
      (art266AttemptedFraudSentencing.expected c).1 = .established ∧
      (50_000_000 ≤ c.targetFraudFen ∨
        c.otherEspeciallySeriousPlot = .established ∨
        (c.massTelecomToUnspecifiedPublic = .established ∧
          (50_000 ≤ c.fraudMessageCount ∨ 5_000 ≤ c.fraudCallPersonCount ∨
            c.especiallyHeinousMeansEspeciallySeriousHarm = .established)))) := by
  constructor
  · simp only [art266AttemptedFraudSentencing, layered2_fst]
    simp [FactStatus.all, FactStatus.and_eq_established_iff, either,
      (negative _).1, (atLeastStatus_iff _ _).1]
    grind
  · simp only [art266AttemptedFraudSentencing, layered2_fst]
    rw [layered2_high_iff _ _ _ _ (by decide)]
    simp [FactStatus.and_eq_established_iff, either, (atLeastStatus_iff _ _).1]

/-- 法释〔2011〕7号第 6 条既遂与未遂并存择一重幅及同档按既遂处罚完备验证定理。 -/
theorem fraudMixedCompletion_resolution_iff (ct atTier : FraudCustodialTier) :
    (ct = atTier → fraudMixedCompletionResolution.expected ct atTier = (ct, .completed)) ∧
    ((fraudMixedCompletionResolution.expected ct atTier).2 = .attempted ↔
      (ct = .upToThreeYearsDetentionOrControl ∧
        (atTier = .threeToTenYears ∨ atTier = .tenYearsOrMoreOrLife)) ∨
      (ct = .threeToTenYears ∧ atTier = .tenYearsOrMoreOrLife)) := by
  cases ct <;> cases atTier <;> decide

/-- 法释〔2011〕7号第 3 条认罪悔罪不起诉或免予刑事处罚资格充要刻画定理。 -/
theorem fraudMinorNonProsecutionEligible_iff (c : FraudCase) :
    fraudMinorNonProsecutionEligible.expected c = .established ↔
      art266CompletedFraudSentencing.expected c =
        (.established, some .upToThreeYearsDetentionOrControl) ∧
      c.confessesAndRepents = .established ∧
      (∃ g ∈ fraudMinorExemptionGrounds.expected, c.minorExemptionGround g = .established) := by
  rcases hOut : art266CompletedFraudSentencing.expected c with ⟨st, tr⟩
  cases st <;> cases tr <;>
    (try (rename_i t; cases t)) <;>
    simp [fraudMinorNonProsecutionEligible, hOut, fraudMinorExemptionGrounds,
      FactStatus.all, FactStatus.and_eq_established_iff, either] <;>
    try grind

/-- 法释〔2011〕7号第 7 条明知提供信用卡、手机卡、通讯工具、传输通道、技术支持、费用结算等帮助共犯充要定理。 -/
theorem fraudKnowingAssistanceAccomplice_iff (c : FraudAssistanceCase) :
    fraudKnowingAssistanceAccomplice.expected c = .established ↔
      c.principalCommitsFraudCrime = .established ∧
      c.knowsPrincipalCommitsFraud = .established ∧
      ((∃ k ∈ fraudAssistanceKinds.expected, c.providedAssistance k = .established) ∨
        c.otherSubstantiveAssistance = .established) := by
  simp [fraudKnowingAssistanceAccomplice, fraudAssistanceKinds,
    FactStatus.all, FactStatus.and_eq_established_iff, either]
  grind

/-- 刑法第 266 条末句“本法另有规定的，依照规定”特别法优先分流与法释〔2011〕7号第 8 条冒充国家机关工作人员诈骗择一重罪定理。 -/
theorem fraudLexSpecialis_and_art8Competition_bifurcation :
    let std : FraudRegionalStandard := ⟨500_000, 5_000_000⟩
    let baseFraud : FraudCase := {
      regionalStandard := std
      deceptiveConductAndIllegalPossessionPurpose := .established
      specialStatuteOverridesArt266 := .negated
      targetsCloseRelativeProperty := .negated
      closeRelativeForgiveness := .negated
      strictlyNecessaryToProsecuteRelative := .negated
      completedFraudFen := 1_000_000
      approachesHugeStandard := .negated
      approachesEspeciallyHugeStandard := .negated
      aggravatingFactor := fun _ => .negated
      isFraudSyndicateRingleader := .negated
      confessesAndRepents := .negated
      minorExemptionGround := fun _ => .negated
    }
    -- 刑法第266条末句特别法优先：同一诈骗事实触犯本法其他专门规定时，排斥第266条普通诈骗罪定罪
    art266CompletedFraudSentencing.expected baseFraud =
      (.established, some .upToThreeYearsDetentionOrControl) ∧
    art266CompletedFraudSentencing.expected
      { baseFraud with specialStatuteOverridesArt266 := .established } = (.negated, none) ∧
    -- 法释〔2011〕7号第8条：诈骗仅达第一档（≤3年）但招摇撞骗达情节严重（3—10年）时，择较重的招摇撞骗罪
    fraudImpersonationCompetition.expected
      ⟨.established, .established, baseFraud⟩ = (.established, some .bluffAndSwindleArt279) ∧
    -- 两罪同处第一档（≤3年）时，诈骗罪并处/单处罚金重于无财产刑的招摇撞骗罪，定诈骗罪
    fraudImpersonationCompetition.expected
      ⟨.established, .negated, baseFraud⟩ = (.established, some .fraudArt266) ∧
    -- 两罪同处3—10年档，或诈骗3—10年对招摇撞骗3年以下，或诈骗达50万元（10年以上/无期）时，均定诈骗罪
    fraudImpersonationCompetition.expected
      ⟨.established, .established, { baseFraud with completedFraudFen := 5_000_000 }⟩ =
      (.established, some .fraudArt266) ∧
    fraudImpersonationCompetition.expected
      ⟨.established, .negated, { baseFraud with completedFraudFen := 5_000_000 }⟩ =
      (.established, some .fraudArt266) ∧
    fraudImpersonationCompetition.expected
      ⟨.established, .established, { baseFraud with completedFraudFen := 50_000_000 }⟩ =
      (.established, some .fraudArt266) ∧
    -- 未冒充国家机关工作人员，或招摇撞骗严重情节待查且诈骗在两档以下时，按三值语义返回否定或待核
    fraudImpersonationCompetition.expected
      ⟨.negated, .established, baseFraud⟩ = (.negated, none) ∧
    fraudImpersonationCompetition.expected
      ⟨.established, .undetermined, baseFraud⟩ = (.established, none) ∧
    fraudImpersonationCompetition.expected
      ⟨.undetermined, .established, baseFraud⟩ = (.undetermined, none) := by
  decide

/-- 法释〔2011〕7号第 9 条在案财物发还方式与第 10 条第三人追缴及善意取得阻却充要定理。 -/
theorem fraudThirdPartyClawback_iff (c : FraudTransferCase) :
    (fraudThirdPartyClawback.expected c = .established ↔
      c.usedToRepayDebtOrTransfer = .established ∧
      (∃ g ∈ fraudClawbackGrounds.expected, c.clawbackGround g = .established) ∧
      c.thirdPartyBonaFideAcquisition = .negated) ∧
    fraudSeizedReturnRule.expected .established .established =
      some .clearOwnershipDirectReturn ∧
    fraudSeizedReturnRule.expected .established .negated =
      some .unclearOwnershipProportionalDeductingRefunded ∧
    fraudSeizedReturnRule.expected .established .undetermined = none ∧
    fraudSeizedReturnRule.expected .negated .established = none := by
  refine ⟨?_, rfl, rfl, rfl, rfl⟩
  simp [fraudThirdPartyClawback, fraudClawbackGrounds,
    FactStatus.all, FactStatus.and_eq_established_iff, either, (negative _).1]

/-- 第 266 条诈骗罪 × 法释〔2011〕7号省级幅度、50 万元全国固定线、第 2 条升档、第 4 条近亲属谅解及第 5 条电信未遂 ±1 分/条数全边界定理。 -/
theorem art266Fraud_all_fen_and_telecom_boundaries :
    let minStd : FraudRegionalStandard := ⟨300_000, 3_000_000⟩
    let maxStd : FraudRegionalStandard := ⟨1_000_000, 10_000_000⟩
    let c0 : FraudCase := {
      regionalStandard := minStd
      deceptiveConductAndIllegalPossessionPurpose := .established
      specialStatuteOverridesArt266 := .negated
      targetsCloseRelativeProperty := .negated
      closeRelativeForgiveness := .negated
      strictlyNecessaryToProsecuteRelative := .negated
      completedFraudFen := 0
      approachesHugeStandard := .negated
      approachesEspeciallyHugeStandard := .negated
      aggravatingFactor := fun _ => .negated
      isFraudSyndicateRingleader := .negated
      confessesAndRepents := .established
      minorExemptionGround := fun | .fullRestitutionBeforeFirstInstanceVerdict => .established | _ => .negated
    }
    let a0 : FraudAttemptCase := {
      regionalStandard := minStd
      attemptedDeceptiveConductAndPossessionPurpose := .established
      specialStatuteOverridesArt266 := .negated
      closeRelativeForgivenSafeHarbor := .negated
      targetFraudFen := 0
      otherSeriousPlot := .negated
      otherEspeciallySeriousPlot := .negated
      massTelecomToUnspecifiedPublic := .established
      fraudMessageCount := 0
      fraudCallPersonCount := 0
      heinousMeansSeriousHarm := .negated
      especiallyHeinousMeansEspeciallySeriousHarm := .negated
    }
    -- 省级标准合法幅度 ±1 分边界：[300_000, 1_000_000] 与 [3_000_000, 10_000_000]
    fraudRegionalStandardValid.expected ⟨299_999, 3_000_000⟩ = .negated ∧
    fraudRegionalStandardValid.expected minStd = .established ∧
    fraudRegionalStandardValid.expected maxStd = .established ∧
    fraudRegionalStandardValid.expected ⟨1_000_001, 10_000_000⟩ = .negated ∧
    fraudRegionalStandardValid.expected ⟨300_000, 2_999_999⟩ = .negated ∧
    fraudRegionalStandardValid.expected ⟨1_000_000, 10_000_001⟩ = .negated ∧
    -- 既遂三档 ±1 分边界：3000元（300_000分）、3万元（3_000_000分）及全国固定50万元（50_000_000分）
    art266CompletedFraudSentencing.expected { c0 with completedFraudFen := 299_999 } = (.negated, none) ∧
    art266CompletedFraudSentencing.expected { c0 with completedFraudFen := 300_000 } =
      (.established, some .upToThreeYearsDetentionOrControl) ∧
    art266CompletedFraudSentencing.expected { c0 with completedFraudFen := 2_999_999 } =
      (.established, some .upToThreeYearsDetentionOrControl) ∧
    art266CompletedFraudSentencing.expected { c0 with completedFraudFen := 3_000_000 } =
      (.established, some .threeToTenYears) ∧
    art266CompletedFraudSentencing.expected { c0 with completedFraudFen := 49_999_999 } =
      (.established, some .threeToTenYears) ∧
    art266CompletedFraudSentencing.expected { c0 with completedFraudFen := 50_000_000 } =
      (.established, some .tenYearsOrMoreOrLife) ∧
    -- 解释第2条第2款“接近数额巨大/特别巨大”+五项加重或集团首要分子升档，以及解释第3条基本档免罚与升档后不可免罚边界
    fraudMinorNonProsecutionEligible.expected { c0 with completedFraudFen := 300_000 } = .established ∧
    fraudMinorNonProsecutionEligible.expected { c0 with completedFraudFen := 3_000_000 } = .negated ∧
    art266CompletedFraudSentencing.expected
      { c0 with completedFraudFen := 2_500_000, approachesHugeStandard := .established,
                isFraudSyndicateRingleader := .established } =
      (.established, some .threeToTenYears) ∧
    art266CompletedFraudSentencing.expected
      { c0 with completedFraudFen := 42_000_000, approachesEspeciallyHugeStandard := .established,
                aggravatingFactor := fun | .vulnerableVictimProperty => .established | _ => .negated } =
      (.established, some .tenYearsOrMoreOrLife) ∧
    -- 解释第4条：近亲属谅解出罪 vs 确有追究刑事责任必要时仍定罪且触发酌情从宽
    art266CompletedFraudSentencing.expected
      { c0 with completedFraudFen := 5_000_000, targetsCloseRelativeProperty := .established,
                closeRelativeForgiveness := .established } = (.negated, none) ∧
    art266CompletedFraudSentencing.expected
      { c0 with completedFraudFen := 5_000_000, targetsCloseRelativeProperty := .established,
                closeRelativeForgiveness := .established,
                strictlyNecessaryToProsecuteRelative := .established } =
      (.established, some .threeToTenYears) ∧
    fraudCloseRelativeLeniency.expected
      { c0 with completedFraudFen := 5_000_000, targetsCloseRelativeProperty := .established,
                closeRelativeForgiveness := .established,
                strictlyNecessaryToProsecuteRelative := .established } = .established ∧
    -- 解释第5条诈骗未遂：仅以数额较大为目标不定罪；目标达3万元、短信5000条、电话500人次入3—10年基准档；10倍（50000条、5000人次）或目标50万元入10年以上基准档
    art266AttemptedFraudSentencing.expected
      { a0 with massTelecomToUnspecifiedPublic := .negated, targetFraudFen := 2_999_999 } = (.negated, none) ∧
    art266AttemptedFraudSentencing.expected
      { a0 with massTelecomToUnspecifiedPublic := .negated, targetFraudFen := 3_000_000 } =
      (.established, some .threeToTenYears) ∧
    art266AttemptedFraudSentencing.expected
      { a0 with massTelecomToUnspecifiedPublic := .negated, targetFraudFen := 49_999_999 } =
      (.established, some .threeToTenYears) ∧
    art266AttemptedFraudSentencing.expected
      { a0 with massTelecomToUnspecifiedPublic := .negated, targetFraudFen := 50_000_000 } =
      (.established, some .tenYearsOrMoreOrLife) ∧
    art266AttemptedFraudSentencing.expected { a0 with fraudMessageCount := 4999 } = (.negated, none) ∧
    art266AttemptedFraudSentencing.expected { a0 with fraudMessageCount := 5000 } =
      (.established, some .threeToTenYears) ∧
    art266AttemptedFraudSentencing.expected { a0 with fraudMessageCount := 49_999 } =
      (.established, some .threeToTenYears) ∧
    art266AttemptedFraudSentencing.expected { a0 with fraudMessageCount := 50_000 } =
      (.established, some .tenYearsOrMoreOrLife) ∧
    art266AttemptedFraudSentencing.expected { a0 with fraudCallPersonCount := 499 } = (.negated, none) ∧
    art266AttemptedFraudSentencing.expected { a0 with fraudCallPersonCount := 500 } =
      (.established, some .threeToTenYears) ∧
    art266AttemptedFraudSentencing.expected { a0 with fraudCallPersonCount := 4999 } =
      (.established, some .threeToTenYears) ∧
    art266AttemptedFraudSentencing.expected { a0 with fraudCallPersonCount := 5000 } =
      (.established, some .tenYearsOrMoreOrLife) ∧
    -- 高档位待查与基础要件待查三值保留分支
    art266CompletedFraudSentencing.expected
      { c0 with completedFraudFen := 300_000, approachesHugeStandard := .undetermined,
                isFraudSyndicateRingleader := .established } = (.established, none) ∧
    art266CompletedFraudSentencing.expected
      { c0 with completedFraudFen := 300_000, deceptiveConductAndIllegalPossessionPurpose := .undetermined } =
      (.undetermined, none) ∧
    art266AttemptedFraudSentencing.expected
      { a0 with fraudMessageCount := 5000, especiallyHeinousMeansEspeciallySeriousHarm := .undetermined } =
      (.established, none) ∧
    art266AttemptedFraudSentencing.expected
      { a0 with fraudMessageCount := 5000, attemptedDeceptiveConductAndPossessionPurpose := .undetermined } =
      (.undetermined, none) := by
  dsimp only
  and_intros <;> decide

/-! ## 第二部分：第 274 条敲诈勒索罪 × 法释〔2013〕10号（2013-04-27 施行）第 1—8 条 -/

/-- 刑法第 274 条敲诈勒索罪三档法定主刑与附加罚金结构（最高档为十年以上有期徒刑并处罚金，区别于诈骗罪不含无期徒刑与没收财产）。 -/
@[legal_model, legal_non_action] inductive ExtortionCustodialTier where
  | upToThreeYearsDetentionOrControl
  | threeToTenYears
  | tenYearsOrMore
  deriving DecidableEq, Repr

@[legal_model] def extortionCustodialTiers : LegalModel (List ExtortionCustodialTier) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 274, "1"⟩,
        "敲诈勒索公私财物，数额较大或者多次敲诈勒索的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；数额巨大或者有其他严重情节的，处三年以上十年以下有期徒刑，并处罚金；数额特别巨大或者有其他特别严重情节的，处十年以上有期徒刑，并处罚金。"⟩
     methods := [.literal]
     conclusion := "敲诈勒索罪以“数额较大”或“多次敲诈勒索”双路径入罪，分三年以下、三至十年、十年以上有期徒刑三档（最高档无无期徒刑）。"
     scopeNote := "罚金刑上下限另依解释第8条（二千元以上、敲诈勒索数额二倍以下；未获财物二千元至十万元）执行。" },
   [.upToThreeYearsDetentionOrControl, .threeToTenYears, .tenYearsOrMore]⟩

@[legal_model] def extortionCustodialTierTerms :
    LegalModel.EnumerationMapping extortionCustodialTiers where
  entries := [
    ("处三年以下有期徒刑、拘役或者管制，并处或者单处罚金", [.upToThreeYearsDetentionOrControl]),
    ("处三年以上十年以下有期徒刑，并处罚金", [.threeToTenYears]),
    ("处十年以上有期徒刑，并处罚金", [.tenYearsOrMore])]

/-- 法释〔2013〕10号第 1 条第 1 款规定的三档全国数额幅度（人民币分）：
- “数额较大”：`[200_000, 500_000]` 分（2,000 元至 5,000 元以上）；
- “数额巨大”：`[3_000_000, 10_000_000]` 分（3 万元至 10 万元以上）；
- “数额特别巨大”：`[30_000_000, 50_000_000]` 分（30 万元至 50 万元以上，区别于诈骗罪 50 万元固定线而设有省级选定幅度）。 -/
@[legal_model] def extortionNationalAmountBandsFen :
    LegalModel ((Nat × Nat) × (Nat × Nat) × (Nat × Nat)) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 1, "1"⟩,
        "敲诈勒索公私财物价值二千元至五千元以上、三万元至十万元以上、三十万元至五十万元以上的，应当分别认定为刑法第二百七十四条规定的“数额较大”、“数额巨大”、“数额特别巨大”。"⟩
     methods := [.literal]
     conclusion := "敲诈勒索罪三档数额均设省级选定幅度：较大2000至5000元、巨大3万至10万元、特别巨大30万至50万元。"
     scopeNote := "返回三元组依次为数额较大、数额巨大、数额特别巨大的全国法定幅度上下限（分）。"
     assumptions := ["金额统一以人民币整数分计（1元 = 100分）。"] },
   ((200_000, 500_000), (3_000_000, 10_000_000), (30_000_000, 50_000_000))⟩

/-- 各省、自治区、直辖市高级人民法院、人民检察院依解释第 1 条第 2 款共同研究确定并报两高批准的本地区敲诈勒索三档执行数额标准（分）。 -/
@[legal_model] structure ExtortionRegionalStandard where
  largerFloorFen : Nat
  hugeFloorFen : Nat
  especiallyHugeFloorFen : Nat
  deriving DecidableEq, Repr

/-- 法释〔2013〕10号第 1 条第 2 款核验省级三档执行标准是否均落入第 1 款法定幅度内。 -/
@[legal_model] def extortionRegionalStandardValid :
    LegalModel (ExtortionRegionalStandard → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 1, "2"⟩,
        "各省、自治区、直辖市高级人民法院、人民检察院可以根据本地区经济发展状况和社会治安状况，在前款规定的数额幅度内，共同研究确定本地区执行的具体数额标准，报最高人民法院、最高人民检察院批准。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨extortionNationalAmountBandsFen.reading.source, .relatedProvision,
        "第1条第1款2000—5000元、3万—10万元、30万—50万元三档幅度。"⟩]
     conclusion := "省级敲诈勒索数额标准须同时满足较大在200_000至500_000分、巨大在3_000_000至10_000_000分、特别巨大在30_000_000至50_000_000分之间。"
     scopeNote := "区别于诈骗解释的备案制，本款要求报最高人民法院、最高人民检察院批准；批准程序完成情况由外部核实。"
     assumptions := ["三档标准均以人民币整数分计。"]
     externalFacts := ["案件管辖地经两高批准的敲诈勒索三档具体执行数额标准（分）。"] },
   fun s =>
     FactStatus.all [
       atLeastStatus 200_000 s.largerFloorFen,
       atLeastStatus s.largerFloorFen 500_000,
       atLeastStatus 3_000_000 s.hugeFloorFen,
       atLeastStatus s.hugeFloorFen 10_000_000,
       atLeastStatus 30_000_000 s.especiallyHugeFloorFen,
       atLeastStatus s.especiallyHugeFloorFen 50_000_000]⟩

/-- 法释〔2013〕10号第 2 条明列的七项“数额较大”可按百分之五十确定的特殊情形。 -/
@[legal_model, legal_non_action] inductive ExtortionAggravatingFactor where
  | priorExtortionCriminalPenalty
  | priorExtortionAdminPenaltyWithinOneYear
  | vulnerableVictim
  | severePublicSafetyOrViolentCrimeThreat
  | mafiaOrEvilForcePretext
  | specialIdentityAbuseOrImpersonation
  | otherSeriousConsequence
  deriving DecidableEq, Repr

@[legal_model] def extortionAggravatingFactors : LegalModel (List ExtortionAggravatingFactor) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 2, "1"⟩,
        "敲诈勒索公私财物，具有下列情形之一的，“数额较大”的标准可以按照本解释第一条规定标准的百分之五十确定："⟩
     methods := [.literal]
     supporting := [
       ⟨⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 2, "1.1"⟩,
        "（一）曾因敲诈勒索受过刑事处罚的；"⟩, .relatedProvision, "第1项曾因敲诈勒索受过刑事处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 2, "1.2"⟩,
        "（二）一年内曾因敲诈勒索受过行政处罚的；"⟩, .relatedProvision, "第2项一年内曾因敲诈勒索受过行政处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 2, "1.3"⟩,
        "（三）对未成年人、残疾人、老年人或者丧失劳动能力人敲诈勒索的；"⟩, .relatedProvision, "第3项针对弱势群体敲诈勒索。"⟩,
       ⟨⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 2, "1.4"⟩,
        "（四）以将要实施放火、爆炸等危害公共安全犯罪或者故意杀人、绑架等严重侵犯公民人身权利犯罪相威胁敲诈勒索的；"⟩,
        .relatedProvision, "第4项以严重危害公共安全或严重暴力犯罪相威胁。"⟩,
       ⟨⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 2, "1.5"⟩,
        "（五）以黑恶势力名义敲诈勒索的；"⟩, .relatedProvision, "第5项以黑恶势力名义敲诈勒索。"⟩,
       ⟨⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 2, "1.6"⟩,
        "（六）利用或者冒充国家机关工作人员、军人、新闻工作者等特殊身份敲诈勒索的；"⟩,
        .relatedProvision, "第6项利用或冒充特殊身份敲诈勒索。"⟩,
       ⟨⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 2, "1.7"⟩,
        "（七）造成其他严重后果的。"⟩, .relatedProvision, "第7项造成其他严重后果。"⟩]
     conclusion := "具备第1至7项情形之一时，“数额较大”入罪门槛可按50%（2 * extortedFen ≥ largerFloorFen）确定。"
     scopeNote := "注意第1项与第2项仅适用于第2条50%折半入罪，不纳入第4条80%升入第二档、第三档的触发范围。" },
   [.priorExtortionCriminalPenalty, .priorExtortionAdminPenaltyWithinOneYear,
    .vulnerableVictim, .severePublicSafetyOrViolentCrimeThreat,
    .mafiaOrEvilForcePretext, .specialIdentityAbuseOrImpersonation, .otherSeriousConsequence]⟩

@[legal_model] def extortionAggravatingFactorTerms :
    LegalModel.EnumerationMapping extortionAggravatingFactors where
  entries := [
    ("受过刑事处罚", [.priorExtortionCriminalPenalty]),
    ("受过行政处罚", [.priorExtortionAdminPenaltyWithinOneYear]),
    ("未成年人、残疾人", [.vulnerableVictim]),
    ("放火、爆炸", [.severePublicSafetyOrViolentCrimeThreat]),
    ("黑恶势力名义", [.mafiaOrEvilForcePretext]),
    ("特殊身份敲诈勒索", [.specialIdentityAbuseOrImpersonation]),
    ("造成其他严重后果", [.otherSeriousConsequence])]

/-- 法释〔2013〕10号第 4 条限定用于触发“数额巨大/特别巨大百分之八十”升档的五项情形（仅限第 2 条第 3 项至第 7 项，严格排除第 1、2 项前科/行政处罚）。 -/
@[legal_model] def extortionEscalationFactors : LegalModel (List ExtortionAggravatingFactor) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 4, "1"⟩,
        "敲诈勒索公私财物，具有本解释第二条第三项至第七项规定的情形之一，数额达到本解释第一条规定的“数额巨大”、“数额特别巨大”百分之八十的，可以分别认定为刑法第二百七十四条规定的“其他严重情节”、“其他特别严重情节”。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 2, "1.3"⟩,
        "（三）对未成年人、残疾人、老年人或者丧失劳动能力人敲诈勒索的；"⟩, .relatedProvision, "第2条第3项。"⟩,
       ⟨⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 2, "1.4"⟩,
        "（四）以将要实施放火、爆炸等危害公共安全犯罪或者故意杀人、绑架等严重侵犯公民人身权利犯罪相威胁敲诈勒索的；"⟩, .relatedProvision, "第2条第4项。"⟩,
       ⟨⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 2, "1.5"⟩,
        "（五）以黑恶势力名义敲诈勒索的；"⟩, .relatedProvision, "第2条第5项。"⟩,
       ⟨⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 2, "1.6"⟩,
        "（六）利用或者冒充国家机关工作人员、军人、新闻工作者等特殊身份敲诈勒索的；"⟩, .relatedProvision, "第2条第6项。"⟩,
       ⟨⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 2, "1.7"⟩,
        "（七）造成其他严重后果的。"⟩, .relatedProvision, "第2条第7项。"⟩]
     conclusion := "第4条升档情节封闭限定于第2条第3项至第7项共五类严重行为或后果情节，不含第1、2项曾受过处罚情形。"
     scopeNote := "同时要求数额达到巨大或特别巨大标准的百分之八十（而非入罪折算的百分之五十）。" },
   [.vulnerableVictim, .severePublicSafetyOrViolentCrimeThreat,
    .mafiaOrEvilForcePretext, .specialIdentityAbuseOrImpersonation, .otherSeriousConsequence]⟩

@[legal_model] def extortionEscalationFactorTerms :
    LegalModel.EnumerationMapping extortionEscalationFactors where
  entries := [
    ("未成年人、残疾人", [.vulnerableVictim]),
    ("放火、爆炸", [.severePublicSafetyOrViolentCrimeThreat]),
    ("黑恶势力名义", [.mafiaOrEvilForcePretext]),
    ("特殊身份敲诈勒索", [.specialIdentityAbuseOrImpersonation]),
    ("造成其他严重后果", [.otherSeriousConsequence])]

/-- 法释〔2013〕10号第 5 条明列的四项敲诈勒索数额较大时认罪悔罪、退赃退赔可不起诉或免予刑事处罚情形。 -/
@[legal_model, legal_non_action] inductive ExtortionMinorExemptionGround where
  | statutoryLeniency
  | noOrMinorShareAndNotPrincipal
  | victimForgiveness
  | otherMinorHarm
  deriving DecidableEq, Repr

@[legal_model] def extortionMinorExemptionGrounds : LegalModel (List ExtortionMinorExemptionGround) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 5, "1"⟩,
        "敲诈勒索数额较大，行为人认罪、悔罪，退赃、退赔，并具有下列情形之一的，可以认定为犯罪情节轻微，不起诉或者免予刑事处罚，由有关部门依法予以行政处罚："⟩
     methods := [.literal]
     supporting := [
       ⟨⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 5, "1.1"⟩,
        "（一）具有法定从宽处罚情节的；"⟩, .relatedProvision, "第1项法定从宽处罚情节。"⟩,
       ⟨⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 5, "1.2"⟩,
        "（二）没有参与分赃或者获赃较少且不是主犯的；"⟩, .relatedProvision, "第2项未分赃或获赃较少且非主犯。"⟩,
       ⟨⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 5, "1.3"⟩,
        "（三）被害人谅解的；"⟩, .relatedProvision, "第3项被害人谅解。"⟩,
       ⟨⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 5, "1.4"⟩,
        "（四）其他情节轻微、危害不大的。"⟩, .relatedProvision, "第4项其他情节轻微危害不大。"⟩]
     conclusion := "区别于诈骗解释第3条将退赃退赔列为五选一子项，敲诈勒索解释第5条将“认罪、悔罪”与“退赃、退赔”并列为共同前提，再叠加四项事由之一。"
     scopeNote := "不起诉或者免予刑事处罚后，由有关部门依法予以行政处罚。" },
   [.statutoryLeniency, .noOrMinorShareAndNotPrincipal, .victimForgiveness, .otherMinorHarm]⟩

@[legal_model] def extortionMinorExemptionGroundTerms :
    LegalModel.EnumerationMapping extortionMinorExemptionGrounds where
  entries := [
    ("具有法定从宽处罚情节", [.statutoryLeniency]),
    ("没有参与分赃或者获赃较少且不是主犯", [.noOrMinorShareAndNotPrincipal]),
    ("被害人谅解", [.victimForgiveness]),
    ("其他情节轻微、危害不大", [.otherMinorHarm])]

/-- 敲诈勒索案件综合核验事实（涵盖刑法第 274 条及法释〔2013〕10号第 1—6、8 条）。 -/
@[legal_model] structure ExtortionCase where
  regionalStandard : ExtortionRegionalStandard
  coerciveThreatAndIllegalPossessionPurpose : FactStatus
  extortedFen : Nat
  obtainedProperty : FactStatus
  extortionCountWithinTwoYears : Nat
  aggravatingFactor : ExtortionAggravatingFactor → FactStatus
  targetsCloseRelativeProperty : FactStatus
  closeRelativeForgiveness : FactStatus
  exceptionalCriminalFindingOnRelative : FactStatus
  victimHasFaultInOccurrence : FactStatus
  manifestlyMinorHarm : FactStatus
  confessesAndRepents : FactStatus
  restitutionAndCompensation : FactStatus
  minorExemptionGround : ExtortionMinorExemptionGround → FactStatus

/-- 法释〔2013〕10号第 2 条“数额较大”按 50% 折半入罪判定（整数交叉相乘：`largerFloorFen ≤ 2 * extortedFen`）。 -/
@[legal_model] def extortionHalfEntryQualifies :
    LegalModel (ExtortionCase → FactStatus) :=
  ⟨{ source := extortionAggravatingFactors.reading.source
     methods := [.literal, .systematic]
     conclusion := "具备解释第2条第1至7项任一情形且敲诈勒索数额达到本地区“数额较大”标准百分之五十（largerFloorFen ≤ 2 * extortedFen）时，满足折半入罪数额条件。"
     scopeNote := "解释第2条表述为“可以按照百分之五十确定”，本模型核定该50%折半门槛是否达成。"
     assumptions := ["50%比例采用整数交叉相乘 largerFloorFen ≤ 2 * extortedFen 精确表达，无奇偶整除截断误差。"]
     externalFacts := ["已核实的敲诈勒索数额（分）、本地区数额较大起点（分）及第2条七项情形。"] },
   fun c =>
     let anyArt2 :=
       (c.aggravatingFactor .priorExtortionCriminalPenalty).or
         ((c.aggravatingFactor .priorExtortionAdminPenaltyWithinOneYear).or
           ((c.aggravatingFactor .vulnerableVictim).or
             ((c.aggravatingFactor .severePublicSafetyOrViolentCrimeThreat).or
               ((c.aggravatingFactor .mafiaOrEvilForcePretext).or
                 ((c.aggravatingFactor .specialIdentityAbuseOrImpersonation).or
                   (c.aggravatingFactor .otherSeriousConsequence))))))
     (atLeastStatus c.regionalStandard.largerFloorFen (2 * c.extortedFen)).and anyArt2⟩

/-- 法释〔2013〕10号第 3 条“多次敲诈勒索”法定标准：二年内敲诈勒索三次以上（`3 ≤ countWithinTwoYears`）。 -/
@[legal_model] def extortionRepeatedQualifies :
    LegalModel (Nat → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 3, "1"⟩,
        "二年内敲诈勒索三次以上的，应当认定为刑法第二百七十四条规定的“多次敲诈勒索”。"⟩
     methods := [.literal]
     conclusion := "二年内实施敲诈勒索满3次即构成刑法第274条独立入罪路径“多次敲诈勒索”，无须另达“数额较大”金额门槛。"
     scopeNote := "二年时间窗口的起算与未经处理的次数累计由外部事实先行核定。"
     assumptions := ["输入为已核定在二年内实施敲诈勒索的自然数次数。"]
     externalFacts := ["二年内实施敲诈勒索的核实次数。"] },
   fun countWithinTwoYears => atLeastStatus 3 countWithinTwoYears⟩

/-- 法释〔2013〕10号第 4 条“数额巨大/特别巨大百分之八十 + 第 2 条第 3—7 项之一”升档判定
（整数交叉相乘：`4 * hugeFloorFen ≤ 5 * extortedFen` 与 `4 * especiallyHugeFloorFen ≤ 5 * extortedFen`）。 -/
@[legal_model] def extortionEightyPercentEscalation :
    LegalModel (ExtortionCase → FactStatus × FactStatus) :=
  ⟨{ source := extortionEscalationFactors.reading.source
     methods := [.literal, .systematic]
     conclusion := "具备第2条第3至7项情形之一时，数额达本地区数额巨大80%（4 * hugeFloorFen ≤ 5 * extortedFen）成立其他严重情节，达数额特别巨大80%（4 * especiallyHugeFloorFen ≤ 5 * extortedFen）成立其他特别严重情节。"
     scopeNote := "第1项刑事处罚前科与第2项一年内行政处罚不触发本条80%升档规则。"
     assumptions := ["百分之八十比例采用整数交叉相乘 4 * floorFen ≤ 5 * extortedFen 精确表达。"]
     externalFacts := ["已核实的敲诈勒索数额（分）、本地区巨大/特别巨大起点（分）及第2条第3—7项情形。"] },
   fun c =>
     let anyArt4Factor :=
       (c.aggravatingFactor .vulnerableVictim).or
         ((c.aggravatingFactor .severePublicSafetyOrViolentCrimeThreat).or
           ((c.aggravatingFactor .mafiaOrEvilForcePretext).or
             ((c.aggravatingFactor .specialIdentityAbuseOrImpersonation).or
               (c.aggravatingFactor .otherSeriousConsequence))))
     ((atLeastStatus (4 * c.regionalStandard.hugeFloorFen) (5 * c.extortedFen)).and anyArt4Factor,
      (atLeastStatus (4 * c.regionalStandard.especiallyHugeFloorFen) (5 * c.extortedFen)).and anyArt4Factor)⟩

/-- 法释〔2013〕10号第 6 条第 1 款敲诈勒索近亲属财物获得谅解一般不认为是犯罪门禁。 -/
@[legal_model] def extortionCloseRelativeSafeHarbor :
    LegalModel (ExtortionCase → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 6, "1"⟩,
        "敲诈勒索近亲属的财物，获得谅解的，一般不认为是犯罪；认定为犯罪的，应当酌情从宽处理。"⟩
     methods := [.literal]
     conclusion := "敲诈勒索近亲属财物、获得谅解且无例外认定为犯罪情形的，不认为是犯罪；例外认定为犯罪的，应当酌情从宽处理。"
     scopeNote := "例外认定为犯罪的情形由外部司法裁量确定后输入 exceptionalCriminalFindingOnRelative。"
     externalFacts := ["是否针对近亲属财物、是否获得谅解及是否属例外仍需认定为犯罪的情形。"] },
   fun c =>
     FactStatus.all [
       c.targetsCloseRelativeProperty,
       c.closeRelativeForgiveness,
       c.exceptionalCriminalFindingOnRelative.not]⟩

/-- 法释〔2013〕10号第 6 条第 2 款被害人存在过错时的不认为是犯罪边界与酌情从宽资格：
返回 `(victimFaultNonCrime, victimFaultLeniency)`：
- 被害人对敲诈勒索发生存在过错且情节显著轻微危害不大的，不认为是犯罪；
- 被害人存在过错但未达情节显著轻微出罪（仍构成犯罪）的，可以对行为人酌情从宽处理。 -/
@[legal_model] def extortionVictimFaultNonCrimeAndLeniency :
    LegalModel (ExtortionCase → FactStatus × FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 6, "2"⟩,
        "被害人对敲诈勒索的发生存在过错的，根据被害人过错程度和案件其他情况，可以对行为人酌情从宽处理；情节显著轻微危害不大的，不认为是犯罪。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨extortionCloseRelativeSafeHarbor.reading.source, .relatedProvision, "第6条第1款家庭近亲属谅解出罪与从宽规定。"⟩]
     conclusion := "民事纠纷或被害人过错引发的敲诈勒索中，过错叠加情节显著轻微危害不大时直接阻却犯罪成立；仍构成犯罪时触发酌情从宽资格。"
     scopeNote := "显著轻微危害不大的实体综合评价由外部核定后输入 manifestlyMinorHarm。"
     externalFacts := ["被害人对敲诈勒索发生是否存在过错、案件是否属于情节显著轻微危害不大。"] },
   fun c =>
     (c.victimHasFaultInOccurrence.and c.manifestlyMinorHarm,
      c.victimHasFaultInOccurrence.and c.manifestlyMinorHarm.not)⟩

/-- 刑法第 274 条 × 法释〔2013〕10号第 1—4、6 条敲诈勒索罪定罪与三档法定刑核定模型：
- 消极出罪排除：排除解释第 6 条第 1 款近亲属谅解不认为是犯罪，以及第 6 条第 2 款被害人过错且情节显著轻微危害不大不认为是犯罪；
- 双入罪路径（第一档，`≤ 36` 个月 + 罚金）：
  1) 标准“数额较大”（`largerFloorFen ≤ extortedFen`）或第 2 条 **50%** 折半“数额较大”（`largerFloorFen ≤ 2 * extortedFen` + 第 1—7 项之一）；
  2) 或第 3 条“多次敲诈勒索”（二年内 `3` 次以上，即使未实际获得财物 `extortedFen = 0` 亦成立）；
- 第二档（`36—120` 个月 + 罚金）：标准“数额巨大”（`hugeFloorFen ≤ extortedFen`）或第 4 条 **80%** 升档（`4 * hugeFloorFen ≤ 5 * extortedFen` + 第 3—7 项之一）；
- 第三档（`≥ 120` 个月有期徒刑 + 罚金）：标准“数额特别巨大”（`especiallyHugeFloorFen ≤ extortedFen`）或第 4 条 **80%** 升档（`4 * especiallyHugeFloorFen ≤ 5 * extortedFen` + 第 3—7 项之一）。 -/
@[legal_model] def art274ExtortionSentencing :
    LegalModel (ExtortionCase → FactStatus × Option ExtortionCustodialTier) :=
  ⟨{ source := extortionCustodialTiers.reading.source
     methods := [.literal, .systematic]
     supporting := [
       ⟨extortionNationalAmountBandsFen.reading.source, .authoritativeInterpretation,
        "解释第1条第1款三档数额幅度。"⟩,
       ⟨extortionRegionalStandardValid.reading.source, .authoritativeInterpretation,
        "解释第1条第2款省级三档具体标准合法幅度。"⟩,
       ⟨extortionAggravatingFactors.reading.source, .authoritativeInterpretation,
        "解释第2条七项情形50%折半入罪标准。"⟩,
       ⟨extortionRepeatedQualifies.reading.source, .authoritativeInterpretation,
        "解释第3条二年内三次以上多次敲诈勒索入罪标准。"⟩,
       ⟨extortionEscalationFactors.reading.source, .authoritativeInterpretation,
        "解释第4条第3—7项情形叠加巨大/特别巨大80%升档标准。"⟩,
       ⟨extortionCloseRelativeSafeHarbor.reading.source, .authoritativeInterpretation,
        "解释第6条第1款近亲属谅解出罪规则。"⟩,
       ⟨extortionVictimFaultNonCrimeAndLeniency.reading.source, .authoritativeInterpretation,
        "解释第6条第2款被害人过错且情节显著轻微出罪规则。"⟩]
     conclusion := "省级标准合法、胁迫索财与非法占有目的成立且排除第6条两类出罪事由后，按较大/50%折半/二年三次双路径入罪，并按巨大/特别巨大或第3—7项叠加80%核定三档刑期。"
     scopeNote := "未既遂案件的从宽依刑法第23条第2款另核；罚金幅度由解释第8条模型配套核验。"
     assumptions := ["extortedFen 与三档省级标准以人民币整数分计，extortionCountWithinTwoYears 为二年内自然数次数。"]
     externalFacts := ["经批准的本地区三档数额标准（分）、敲诈勒索数额（分）、二年内次数、七项特殊情形及近亲属谅解/被害人过错事实。"] },
   fun c =>
     let validStd := extortionRegionalStandardValid.expected c.regionalStandard
     let base := FactStatus.all [
       validStd,
       c.coerciveThreatAndIllegalPossessionPurpose,
       (extortionCloseRelativeSafeHarbor.expected c).not,
       (extortionVictimFaultNonCrimeAndLeniency.expected c).1.not]
     let (escHuge, escEspHuge) := extortionEightyPercentEscalation.expected c
     let tier3 := (atLeastStatus c.regionalStandard.especiallyHugeFloorFen c.extortedFen).or escEspHuge
     let tier2 := (atLeastStatus c.regionalStandard.hugeFloorFen c.extortedFen).or escHuge
     let tier1 :=
       (atLeastStatus c.regionalStandard.largerFloorFen c.extortedFen).or
         ((extortionHalfEntryQualifies.expected c).or
           ((extortionRepeatedQualifies.expected c.extortionCountWithinTwoYears).or
             (tier2.or tier3)))
     let liab := base.and tier1
     match liab with
     | .established =>
       match tier3, tier2 with
       | .established, _ => (.established, some .tenYearsOrMore)
       | .negated, .established => (.established, some .threeToTenYears)
       | .negated, .negated => (.established, some .upToThreeYearsDetentionOrControl)
       | _, _ => (.established, none)
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)⟩

/-- 法释〔2013〕10号第 5 条敲诈勒索数额较大时不起诉或免予刑事处罚资格核定：
须处于第一档（未升入巨大/严重或更高档），且同时具备认罪悔罪、退赃退赔以及第 5 条四项情形之一。 -/
@[legal_model] def extortionMinorNonProsecutionEligible :
    LegalModel (ExtortionCase → FactStatus) :=
  ⟨{ source := extortionMinorExemptionGrounds.reading.source
     methods := [.literal, .systematic]
     supporting := [
       ⟨extortionCustodialTiers.reading.source, .relatedProvision, "刑法第274条数额较大第一档定位。"⟩]
     conclusion := "敲诈勒索处于第一档基本刑幅度、行为人认罪悔罪且退赃退赔并具四项从宽事由之一时，满足认定犯罪情节轻微不起诉或免罚条件。"
     scopeNote := "本条明文限于“敲诈勒索数额较大”基本档，已升入巨大/其他严重情节及以上档位的不适用。"
     externalFacts := ["行为人是否认罪悔罪、是否退赃退赔及是否具备第5条四项情形之一。"] },
   fun c =>
     let inBasicTier :=
       match art274ExtortionSentencing.expected c with
       | (.established, some .upToThreeYearsDetentionOrControl) => FactStatus.established
       | (.established, none) => .undetermined
       | (.undetermined, _) => .undetermined
       | _ => .negated
     let anyGround :=
       (c.minorExemptionGround .statutoryLeniency).or
         ((c.minorExemptionGround .noOrMinorShareAndNotPrincipal).or
           ((c.minorExemptionGround .victimForgiveness).or
             (c.minorExemptionGround .otherMinorHarm)))
     FactStatus.all [inBasicTier, c.confessesAndRepents, c.restitutionAndCompensation, anyGround]⟩

/-- 法释〔2013〕10号第 7 条明知他人实施敲诈勒索犯罪而提供帮助的五类明列方式（对比诈骗解释第 7 条未单列“费用结算”）。 -/
@[legal_model, legal_non_action] inductive ExtortionAssistanceKind where
  | creditCard
  | simCard
  | commTool
  | commTransmissionChannel
  | networkTechSupport
  deriving DecidableEq, Repr

@[legal_model] def extortionAssistanceKinds : LegalModel (List ExtortionAssistanceKind) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 7, "1"⟩,
        "明知他人实施敲诈勒索犯罪，为其提供信用卡、手机卡、通讯工具、通讯传输通道、网络技术支持等帮助的，以共同犯罪论处。"⟩
     methods := [.literal]
     conclusion := "解释第7条明列信用卡、手机卡、通讯工具、通讯传输通道、网络技术支持五类敲诈勒索共同犯罪帮助方式。"
     scopeNote := "“等帮助”保留其他同质实质帮助行为的开放事实核定。" },
   [.creditCard, .simCard, .commTool, .commTransmissionChannel, .networkTechSupport]⟩

@[legal_model] def extortionAssistanceKindTerms :
    LegalModel.EnumerationMapping extortionAssistanceKinds where
  entries := [
    ("信用卡", [.creditCard]),
    ("手机卡", [.simCard]),
    ("通讯工具", [.commTool]),
    ("通讯传输通道", [.commTransmissionChannel]),
    ("网络技术支持", [.networkTechSupport])]

/-- 法释〔2013〕10号第 7 条敲诈勒索共同犯罪帮助人核验事实。 -/
@[legal_model] structure ExtortionAssistanceCase where
  principalCommitsExtortionCrime : FactStatus
  knowsPrincipalCommitsExtortion : FactStatus
  providedAssistance : ExtortionAssistanceKind → FactStatus
  otherSubstantiveAssistance : FactStatus

/-- 法释〔2013〕10号第 7 条明知他人实施敲诈勒索犯罪提供帮助以共同犯罪论处模型。 -/
@[legal_model] def extortionKnowingAssistanceAccomplice :
    LegalModel (ExtortionAssistanceCase → FactStatus) :=
  ⟨{ source := extortionAssistanceKinds.reading.source
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 25, "1"⟩,
        "共同犯罪是指二人以上共同故意犯罪。"⟩,
        .companionNorm, "刑法第25条第1款共同犯罪一般规定。"⟩]
     conclusion := "他人实施敲诈勒索犯罪成立、行为人主观明知且提供信用卡、手机卡、通讯工具、通讯传输通道、网络技术支持等帮助之一的，以敲诈勒索罪共犯论处。"
     scopeNote := "与帮信罪等罪名的竞合择一由外部另核。"
     externalFacts := ["正犯实施敲诈勒索犯罪事实、帮助人主观明知及五类明列或其他实质帮助行为。"] },
   fun c =>
     let anyHelp :=
       (c.providedAssistance .creditCard).or
         ((c.providedAssistance .simCard).or
           ((c.providedAssistance .commTool).or
             ((c.providedAssistance .commTransmissionChannel).or
               ((c.providedAssistance .networkTechSupport).or c.otherSubstantiveAssistance))))
     FactStatus.all [c.principalCommitsExtortionCrime, c.knowsPrincipalCommitsExtortion, anyHelp]⟩

/-- 法释〔2013〕10号第 8 条敲诈勒索罪法定罚金刑上下限核验模型（人民币分）：
- 已获得财物（`obtainedProperty = .established`）：`200_000 ≤ fineFen ≤ 2 * extortedFen`（二千元以上、敲诈勒索数额的二倍以下）；
- 没有获得财物（`obtainedProperty = .negated`，如多次敲诈勒索均未得逞或敲诈勒索未遂）：`200_000 ≤ fineFen ≤ 10_000_000`（二千元以上十万元以下）。 -/
@[legal_model] def extortionFineCompliant :
    LegalModel (ExtortionCase → Nat → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_10" "最高人民法院、最高人民检察院关于办理敲诈勒索刑事案件适用法律若干问题的解释", "2013-04-27", 8, "1"⟩,
        "对犯敲诈勒索罪的被告人，应当在二千元以上、敲诈勒索数额的二倍以下判处罚金；被告人没有获得财物的，应当在二千元以上十万元以下判处罚金。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨extortionCustodialTiers.reading.source, .relatedProvision, "刑法第274条三档均规定并处（或第一档单处）罚金。"⟩]
     conclusion := "构成敲诈勒索罪时，已获得财物的罚金须在200_000分（2000元）至2倍敲诈勒索数额之间；未获得财物的罚金须在200_000分（2000元）至10_000_000分（10万元）之间。"
     scopeNote := "适用于已获财物且数额满1000元（100_000分，覆盖全部数额较大及第2条50%折半入罪情形）或未获财物案件；多次敲诈勒索既遂总额低于1000元时的罚金协调适用不在本模型确定化范围内。"
     assumptions := ["fineFen 与 extortedFen 均以人民币整数分计（2000元 = 200_000分，10万元 = 10_000_000分）。"]
     externalFacts := ["被告人是否构成敲诈勒索罪、是否实际获得财物、敲诈勒索数额（分）及拟判处罚金数额（分）。"] },
   fun c fineFen =>
     let convicted := (art274ExtortionSentencing.expected c).1
     let rangeOk :=
       match c.obtainedProperty with
       | .established =>
         (atLeastStatus 200_000 fineFen).and (atLeastStatus fineFen (2 * c.extortedFen))
       | .negated =>
         (atLeastStatus 200_000 fineFen).and (atLeastStatus fineFen 10_000_000)
       | .undetermined => .undetermined
     convicted.and rangeOk⟩

/-! ### 第二部分核心定理：第 274 条双路径入罪、`50%` 对 `80%` 非对称比例升档与 ±1 分边界 -/

/-- 法释〔2013〕10号第 1 条三档省级数额幅度（对比诈骗罪第 3 档亦为 `[30_000_000, 50_000_000]` 省级区间）充要刻画定理。 -/
theorem extortionRegionalStandardValid_iff (s : ExtortionRegionalStandard) :
    extortionNationalAmountBandsFen.expected =
      ((200_000, 500_000), (3_000_000, 10_000_000), (30_000_000, 50_000_000)) ∧
    (extortionRegionalStandardValid.expected s = .established ↔
      200_000 ≤ s.largerFloorFen ∧ s.largerFloorFen ≤ 500_000 ∧
      3_000_000 ≤ s.hugeFloorFen ∧ s.hugeFloorFen ≤ 10_000_000 ∧
      30_000_000 ≤ s.especiallyHugeFloorFen ∧ s.especiallyHugeFloorFen ≤ 50_000_000) := by
  refine ⟨rfl, ?_⟩
  simp [extortionRegionalStandardValid, FactStatus.all, FactStatus.and_eq_established_iff,
    (atLeastStatus_iff _ _).1]

/-- 刑法第 274 条 × 法释〔2013〕10号第 1—3 条“数额较大 / 50% 折半 / 二年内三次多次敲诈勒索”入罪充要刻画定理。 -/
theorem extortionDualEntry_and_halfThreshold_iff (c : ExtortionCase) :
    (art274ExtortionSentencing.expected c).1 = .established ↔
      extortionRegionalStandardValid.expected c.regionalStandard = .established ∧
      c.coerciveThreatAndIllegalPossessionPurpose = .established ∧
      extortionCloseRelativeSafeHarbor.expected c = .negated ∧
      (extortionVictimFaultNonCrimeAndLeniency.expected c).1 = .negated ∧
      (c.regionalStandard.largerFloorFen ≤ c.extortedFen ∨
        (c.regionalStandard.largerFloorFen ≤ 2 * c.extortedFen ∧
          ∃ f ∈ extortionAggravatingFactors.expected, c.aggravatingFactor f = .established) ∨
        3 ≤ c.extortionCountWithinTwoYears ∨
        c.regionalStandard.hugeFloorFen ≤ c.extortedFen ∨
        c.regionalStandard.especiallyHugeFloorFen ≤ c.extortedFen ∨
        ((4 * c.regionalStandard.hugeFloorFen ≤ 5 * c.extortedFen ∨
          4 * c.regionalStandard.especiallyHugeFloorFen ≤ 5 * c.extortedFen) ∧
         ∃ f ∈ extortionEscalationFactors.expected, c.aggravatingFactor f = .established)) := by
  simp only [art274ExtortionSentencing, extortionHalfEntryQualifies, extortionRepeatedQualifies,
    extortionEightyPercentEscalation, extortionAggravatingFactors, extortionEscalationFactors,
    layered3_fst]
  simp [FactStatus.all, FactStatus.and_eq_established_iff, either,
    (negative _).1, (atLeastStatus_iff _ _).1]
  grind

/-- 刑法第 274 条 × 法释〔2013〕10号第 4 条第二档（3—10 年）与第三档（10 年以上有期徒刑）80% 交叉相乘升档充要定理。 -/
theorem art274Extortion_tier_iff (c : ExtortionCase) :
    (art274ExtortionSentencing.expected c = (.established, some .tenYearsOrMore) ↔
      (art274ExtortionSentencing.expected c).1 = .established ∧
      (c.regionalStandard.especiallyHugeFloorFen ≤ c.extortedFen ∨
        (4 * c.regionalStandard.especiallyHugeFloorFen ≤ 5 * c.extortedFen ∧
          ∃ f ∈ extortionEscalationFactors.expected, c.aggravatingFactor f = .established))) ∧
    (art274ExtortionSentencing.expected c = (.established, some .threeToTenYears) ↔
      (art274ExtortionSentencing.expected c).1 = .established ∧
      c.extortedFen < c.regionalStandard.especiallyHugeFloorFen ∧
      (extortionEightyPercentEscalation.expected c).2 = .negated ∧
      (c.regionalStandard.hugeFloorFen ≤ c.extortedFen ∨
        (4 * c.regionalStandard.hugeFloorFen ≤ 5 * c.extortedFen ∧
          ∃ f ∈ extortionEscalationFactors.expected, c.aggravatingFactor f = .established))) := by
  constructor
  · simp only [art274ExtortionSentencing, layered3_fst]
    rw [layered3_top_iff _ _ _ _ _ _ (by decide) (by decide)]
    simp [extortionEightyPercentEscalation, extortionEscalationFactors,
      FactStatus.and_eq_established_iff, either, (atLeastStatus_iff _ _).1]
  · simp only [art274ExtortionSentencing, layered3_fst]
    rw [layered3_mid_iff _ _ _ _ _ _ (by decide) (by decide)]
    simp only [either, neither, (atLeastStatus_iff _ _).1, (atLeastStatus_iff _ _).2]
    have hEsc1 : (extortionEightyPercentEscalation.expected c).1 = .established ↔
        4 * c.regionalStandard.hugeFloorFen ≤ 5 * c.extortedFen ∧
        ∃ f ∈ extortionEscalationFactors.expected, c.aggravatingFactor f = .established := by
      simp [extortionEightyPercentEscalation, extortionEscalationFactors,
        FactStatus.and_eq_established_iff, either, (atLeastStatus_iff _ _).1]
    rw [hEsc1]
    grind

/-- **非对称比例与情节子集定理（`50%` 折半入罪 vs `80%` 升档 + 第 1、2 项排除）**：
对任意合法省级标准 `s` 与具备基础构成要件的敲诈勒索案件 `c`：
1. **入罪 `50%` 对升档 `80%` 非对称**：数额满 `largerFloorFen` 的 **50%**（`s.largerFloorFen ≤ 2 * c.extortedFen`）且具第 1—7 项任一情形即足以入罪；但即便具备全部七项加重情形，数额处于 `hugeFloorFen` 的 `50%` 乃至任何未满 **80%** 的区间（`5 * c.extortedFen < 4 * s.hugeFloorFen`）时，恒不触发第 4 条“其他严重情节”或“其他特别严重情节”，严格停留于第一档（`≤ 36` 个月）；
2. **第 1、2 项与第 3—7 项非对称**：第 1 项（曾因敲诈勒索受过刑事处罚）与第 2 项（一年内曾受行政处罚）可触发第 2 条 `50%` 折半入罪，但在第 3—7 项均经否定时，即便数额已达 `hugeFloorFen` 的 `80%` 以上且未满 `100%`（`4 * s.hugeFloorFen ≤ 5 * c.extortedFen ∧ c.extortedFen < s.hugeFloorFen`），仍不触发第 4 条升档。 -/
theorem extortion_asymmetric_50pct_entry_vs_80pct_escalation (c : ExtortionCase)
    (hStd : extortionRegionalStandardValid.expected c.regionalStandard = .established)
    (hThreat : c.coerciveThreatAndIllegalPossessionPurpose = .established)
    (hNoRel : extortionCloseRelativeSafeHarbor.expected c = .negated)
    (hNoFault : (extortionVictimFaultNonCrimeAndLeniency.expected c).1 = .negated) :
    -- (1) 满数额较大50%但未满数额巨大80%：纵使七项加重情形全满，亦仅入第一档而不升入第二、三档
    (c.regionalStandard.largerFloorFen ≤ 2 * c.extortedFen →
      (∃ f ∈ extortionAggravatingFactors.expected, c.aggravatingFactor f = .established) →
      5 * c.extortedFen < 4 * c.regionalStandard.hugeFloorFen →
      art274ExtortionSentencing.expected c =
        (.established, some .upToThreeYearsDetentionOrControl)) ∧
    -- (2) 达数额巨大80%但未满100%，且仅具第1项或第2项（第3—7项均否定）：可入第一档，但绝不升入第二档
    (4 * c.regionalStandard.hugeFloorFen ≤ 5 * c.extortedFen →
      c.extortedFen < c.regionalStandard.hugeFloorFen →
      (∀ f ∈ extortionEscalationFactors.expected, c.aggravatingFactor f = .negated) →
      art274ExtortionSentencing.expected c =
        (.established, some .upToThreeYearsDetentionOrControl)) := by
  have ⟨_, hValid⟩ := extortionRegionalStandardValid_iff c.regionalStandard
  obtain ⟨hL1, hL2, hH1, hH2, hE1, hE2⟩ := hValid.mp hStd
  constructor
  · intro hHalf hAny hBelow80
    have hBelowHuge : c.extortedFen < c.regionalStandard.hugeFloorFen := by omega
    have hBelowEsp80 : 5 * c.extortedFen < 4 * c.regionalStandard.especiallyHugeFloorFen := by omega
    have hBelowEsp : c.extortedFen < c.regionalStandard.especiallyHugeFloorFen := by omega
    have hLiab : (art274ExtortionSentencing.expected c).1 = .established := by
      rw [extortionDualEntry_and_halfThreshold_iff]
      exact ⟨hStd, hThreat, hNoRel, hNoFault, .inr (.inl ⟨hHalf, hAny⟩)⟩
    simp only [art274ExtortionSentencing, layered3_fst] at hLiab ⊢
    rw [layered3_lo_iff _ _ _ _ _ _ (by decide) (by decide)]
    refine ⟨hLiab, ?_, ?_⟩
    · simp [extortionEightyPercentEscalation, neither,
        (atLeastStatus_iff _ _).2.mpr hBelowEsp, (atLeastStatus_iff _ _).2.mpr hBelowEsp80,
        FactStatus.and]
    · simp [extortionEightyPercentEscalation, neither,
        (atLeastStatus_iff _ _).2.mpr hBelowHuge, (atLeastStatus_iff _ _).2.mpr hBelow80,
        FactStatus.and]
  · intro hAt80 hBelowHuge hNo3To7
    have hAboveLarger : c.regionalStandard.largerFloorFen ≤ c.extortedFen := by omega
    have hBelowEsp : c.extortedFen < c.regionalStandard.especiallyHugeFloorFen := by omega
    have hF3 : c.aggravatingFactor .vulnerableVictim = .negated :=
      hNo3To7 .vulnerableVictim (by decide)
    have hF4 : c.aggravatingFactor .severePublicSafetyOrViolentCrimeThreat = .negated :=
      hNo3To7 .severePublicSafetyOrViolentCrimeThreat (by decide)
    have hF5 : c.aggravatingFactor .mafiaOrEvilForcePretext = .negated :=
      hNo3To7 .mafiaOrEvilForcePretext (by decide)
    have hF6 : c.aggravatingFactor .specialIdentityAbuseOrImpersonation = .negated :=
      hNo3To7 .specialIdentityAbuseOrImpersonation (by decide)
    have hF7 : c.aggravatingFactor .otherSeriousConsequence = .negated :=
      hNo3To7 .otherSeriousConsequence (by decide)
    have hLiab : (art274ExtortionSentencing.expected c).1 = .established := by
      rw [extortionDualEntry_and_halfThreshold_iff]
      exact ⟨hStd, hThreat, hNoRel, hNoFault, .inl hAboveLarger⟩
    simp only [art274ExtortionSentencing, layered3_fst] at hLiab ⊢
    rw [layered3_lo_iff _ _ _ _ _ _ (by decide) (by decide)]
    refine ⟨hLiab, ?_, ?_⟩
    · simp [extortionEightyPercentEscalation,
        (atLeastStatus_iff _ _).2.mpr hBelowEsp, hF3, hF4, hF5, hF6, hF7,
        FactStatus.or, fact_absorb]
    · simp [extortionEightyPercentEscalation,
        (atLeastStatus_iff _ _).2.mpr hBelowHuge, hF3, hF4, hF5, hF6, hF7,
        FactStatus.or, fact_absorb]

@[legal_auxiliary "将敲诈勒索罪核定输出映射为严格递增的自然数刑档序，供金额单调性定理比较"]
def extortionSentencingRank : FactStatus × Option ExtortionCustodialTier → Nat
  | (.established, some .tenYearsOrMore) => 4
  | (.established, some .threeToTenYears) => 3
  | (.established, some .upToThreeYearsDetentionOrControl) => 2
  | (.established, none) => 1
  | _ => 0

/-- 敲诈勒索数额单调性定理：其他事实固定且加重情节已查明（无未决状态）时，敲诈勒索数额（分）增加永不降低定罪状态与法定刑档位。 -/
theorem art274Extortion_monotonic_in_amount (c : ExtortionCase) (m n : Nat)
    (hmn : m ≤ n)
    (hFacDet : ∀ f, c.aggravatingFactor f ≠ .undetermined) :
    extortionSentencingRank (art274ExtortionSentencing.expected { c with extortedFen := m }) ≤
    extortionSentencingRank (art274ExtortionSentencing.expected { c with extortedFen := n }) := by
  have hAny2Refl : DetStatusLe
      ((c.aggravatingFactor .priorExtortionCriminalPenalty).or
        ((c.aggravatingFactor .priorExtortionAdminPenaltyWithinOneYear).or
          ((c.aggravatingFactor .vulnerableVictim).or
            ((c.aggravatingFactor .severePublicSafetyOrViolentCrimeThreat).or
              ((c.aggravatingFactor .mafiaOrEvilForcePretext).or
                ((c.aggravatingFactor .specialIdentityAbuseOrImpersonation).or
                  (c.aggravatingFactor .otherSeriousConsequence)))))))
      ((c.aggravatingFactor .priorExtortionCriminalPenalty).or
        ((c.aggravatingFactor .priorExtortionAdminPenaltyWithinOneYear).or
          ((c.aggravatingFactor .vulnerableVictim).or
            ((c.aggravatingFactor .severePublicSafetyOrViolentCrimeThreat).or
              ((c.aggravatingFactor .mafiaOrEvilForcePretext).or
                ((c.aggravatingFactor .specialIdentityAbuseOrImpersonation).or
                  (c.aggravatingFactor .otherSeriousConsequence))))))) :=
    detStatusLe_or (detStatusLe_refl _ (hFacDet _))
      (detStatusLe_or (detStatusLe_refl _ (hFacDet _))
        (detStatusLe_or (detStatusLe_refl _ (hFacDet _))
          (detStatusLe_or (detStatusLe_refl _ (hFacDet _))
            (detStatusLe_or (detStatusLe_refl _ (hFacDet _))
              (detStatusLe_or (detStatusLe_refl _ (hFacDet _)) (detStatusLe_refl _ (hFacDet _)))))))
  have hAny4Refl : DetStatusLe
      ((c.aggravatingFactor .vulnerableVictim).or
        ((c.aggravatingFactor .severePublicSafetyOrViolentCrimeThreat).or
          ((c.aggravatingFactor .mafiaOrEvilForcePretext).or
            ((c.aggravatingFactor .specialIdentityAbuseOrImpersonation).or
              (c.aggravatingFactor .otherSeriousConsequence)))))
      ((c.aggravatingFactor .vulnerableVictim).or
        ((c.aggravatingFactor .severePublicSafetyOrViolentCrimeThreat).or
          ((c.aggravatingFactor .mafiaOrEvilForcePretext).or
            ((c.aggravatingFactor .specialIdentityAbuseOrImpersonation).or
              (c.aggravatingFactor .otherSeriousConsequence))))) :=
    detStatusLe_or (detStatusLe_refl _ (hFacDet _))
      (detStatusLe_or (detStatusLe_refl _ (hFacDet _))
        (detStatusLe_or (detStatusLe_refl _ (hFacDet _))
          (detStatusLe_or (detStatusLe_refl _ (hFacDet _)) (detStatusLe_refl _ (hFacDet _)))))
  have hRelEq : ∀ k, extortionCloseRelativeSafeHarbor.expected { c with extortedFen := k } =
      extortionCloseRelativeSafeHarbor.expected c := fun _ => rfl
  have hFaultEq : ∀ k, extortionVictimFaultNonCrimeAndLeniency.expected { c with extortedFen := k } =
      extortionVictimFaultNonCrimeAndLeniency.expected c := fun _ => rfl
  simp only [art274ExtortionSentencing, extortionHalfEntryQualifies,
    extortionRepeatedQualifies, extortionEightyPercentEscalation, hRelEq, hFaultEq]
  have ht3 := detStatusLe_or
    (detStatusLe_atLeast c.regionalStandard.especiallyHugeFloorFen m n hmn)
    (detStatusLe_and (detStatusLe_atLeast (4 * c.regionalStandard.especiallyHugeFloorFen) (5 * m) (5 * n) (by omega))
      hAny4Refl)
  have ht2 := detStatusLe_or
    (detStatusLe_atLeast c.regionalStandard.hugeFloorFen m n hmn)
    (detStatusLe_and (detStatusLe_atLeast (4 * c.regionalStandard.hugeFloorFen) (5 * m) (5 * n) (by omega))
      hAny4Refl)
  have hHalf := detStatusLe_and
    (detStatusLe_atLeast c.regionalStandard.largerFloorFen (2 * m) (2 * n) (by omega))
    hAny2Refl
  have hRep := detStatusLe_atLeast 3 c.extortionCountWithinTwoYears c.extortionCountWithinTwoYears (Nat.le_refl _)
  have ht1 := detStatusLe_or (detStatusLe_atLeast c.regionalStandard.largerFloorFen m n hmn)
    (detStatusLe_or hHalf (detStatusLe_or hRep (detStatusLe_or ht2 ht3)))
  exact layered3_rank_mono extortionSentencingRank
    .tenYearsOrMore .threeToTenYears .upToThreeYearsDetentionOrControl
    ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩ _ _ _ _ _ _ _ ht1 ht2 ht3

/-- 法释〔2013〕10号第 6 条第 1、2 款近亲属谅解出罪与被害人过错（显著轻微出罪 vs 构成犯罪从宽）充要刻画定理。 -/
theorem extortionArt6_relative_and_victimFault_boundary_iff (c : ExtortionCase) :
    (extortionCloseRelativeSafeHarbor.expected c = .established ↔
      c.targetsCloseRelativeProperty = .established ∧
      c.closeRelativeForgiveness = .established ∧
      c.exceptionalCriminalFindingOnRelative = .negated) ∧
    ((extortionVictimFaultNonCrimeAndLeniency.expected c).1 = .established ↔
      c.victimHasFaultInOccurrence = .established ∧
      c.manifestlyMinorHarm = .established) ∧
    ((extortionVictimFaultNonCrimeAndLeniency.expected c).2 = .established ↔
      c.victimHasFaultInOccurrence = .established ∧
      c.manifestlyMinorHarm = .negated) ∧
    ((extortionCloseRelativeSafeHarbor.expected c = .established ∨
      (extortionVictimFaultNonCrimeAndLeniency.expected c).1 = .established) →
      art274ExtortionSentencing.expected c = (.negated, none)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp [extortionCloseRelativeSafeHarbor, FactStatus.all,
      FactStatus.and_eq_established_iff, (negative _).1]
  · simp [extortionVictimFaultNonCrimeAndLeniency, FactStatus.and_eq_established_iff]
  · simp [extortionVictimFaultNonCrimeAndLeniency, FactStatus.and_eq_established_iff, (negative _).1]
  · rintro (hRel | hFault)
    · simp [art274ExtortionSentencing, hRel, FactStatus.all, FactStatus.not, fact_absorb]
    · simp [art274ExtortionSentencing, hFault, FactStatus.all, FactStatus.not, fact_absorb]

/-- 法释〔2013〕10号第 5 条认罪悔罪且退赃退赔不起诉或免予刑事处罚资格充要刻画定理。 -/
theorem extortionMinorNonProsecutionEligible_iff (c : ExtortionCase) :
    extortionMinorNonProsecutionEligible.expected c = .established ↔
      art274ExtortionSentencing.expected c =
        (.established, some .upToThreeYearsDetentionOrControl) ∧
      c.confessesAndRepents = .established ∧
      c.restitutionAndCompensation = .established ∧
      (∃ g ∈ extortionMinorExemptionGrounds.expected, c.minorExemptionGround g = .established) := by
  rcases hOut : art274ExtortionSentencing.expected c with ⟨st, tr⟩
  cases st <;> cases tr <;>
    (try (rename_i t; cases t)) <;>
    simp [extortionMinorNonProsecutionEligible, hOut, extortionMinorExemptionGrounds,
      FactStatus.all, FactStatus.and_eq_established_iff, either] <;>
    try grind

/-- 法释〔2013〕10号第 7 条明知提供信用卡、手机卡、通讯工具、通讯传输通道、网络技术支持等帮助共犯充要定理。 -/
theorem extortionKnowingAssistanceAccomplice_iff (c : ExtortionAssistanceCase) :
    extortionKnowingAssistanceAccomplice.expected c = .established ↔
      c.principalCommitsExtortionCrime = .established ∧
      c.knowsPrincipalCommitsExtortion = .established ∧
      ((∃ k ∈ extortionAssistanceKinds.expected, c.providedAssistance k = .established) ∨
        c.otherSubstantiveAssistance = .established) := by
  simp [extortionKnowingAssistanceAccomplice, extortionAssistanceKinds,
    FactStatus.all, FactStatus.and_eq_established_iff, either]
  grind

/-- 法释〔2013〕10号第 8 条敲诈勒索罚金刑法定区间（已获财物 `[200_000, 2 * extortedFen]` vs 未获财物 `[200_000, 10_000_000]`）充要定理。 -/
theorem extortionFineCompliant_iff (c : ExtortionCase) (fineFen : Nat) :
    extortionFineCompliant.expected c fineFen = .established ↔
      (art274ExtortionSentencing.expected c).1 = .established ∧
      ((c.obtainedProperty = .established ∧ 200_000 ≤ fineFen ∧ fineFen ≤ 2 * c.extortedFen) ∨
       (c.obtainedProperty = .negated ∧ 200_000 ≤ fineFen ∧ fineFen ≤ 10_000_000)) := by
  simp only [extortionFineCompliant, FactStatus.and_eq_established_iff]
  cases hOb : c.obtainedProperty
  · simp [FactStatus.and_eq_established_iff, (atLeastStatus_iff _ _).1]
  · simp [FactStatus.and_eq_established_iff, (atLeastStatus_iff _ _).1]
  · simp

/-- 第 274 条敲诈勒索罪 × 法释〔2013〕10号全量 ±1 分、次数、交叉相乘（含 `hugeFloor = 3万元` 时 `23,999 元 / 23,999.99 元` 对 `24,000 元` 精确升档线）及罚金边界定理。 -/
theorem art274Extortion_all_fen_count_and_fine_boundaries :
    let minStd : ExtortionRegionalStandard := ⟨200_000, 3_000_000, 30_000_000⟩
    let maxStd : ExtortionRegionalStandard := ⟨500_000, 10_000_000, 50_000_000⟩
    let oddStd : ExtortionRegionalStandard := ⟨200_001, 3_000_001, 30_000_001⟩
    let e0 : ExtortionCase := {
      regionalStandard := minStd
      coerciveThreatAndIllegalPossessionPurpose := .established
      extortedFen := 0
      obtainedProperty := .established
      extortionCountWithinTwoYears := 1
      aggravatingFactor := fun _ => .negated
      targetsCloseRelativeProperty := .negated
      closeRelativeForgiveness := .negated
      exceptionalCriminalFindingOnRelative := .negated
      victimHasFaultInOccurrence := .negated
      manifestlyMinorHarm := .negated
      confessesAndRepents := .established
      restitutionAndCompensation := .established
      minorExemptionGround := fun | .victimForgiveness => .established | _ => .negated
    }
    -- 省级三档标准幅度 ±1 分边界：[200_000, 500_000]、[3_000_000, 10_000_000]、[30_000_000, 50_000_000]
    extortionRegionalStandardValid.expected ⟨199_999, 3_000_000, 30_000_000⟩ = .negated ∧
    extortionRegionalStandardValid.expected minStd = .established ∧
    extortionRegionalStandardValid.expected maxStd = .established ∧
    extortionRegionalStandardValid.expected ⟨500_001, 10_000_000, 50_000_000⟩ = .negated ∧
    extortionRegionalStandardValid.expected ⟨200_000, 2_999_999, 30_000_000⟩ = .negated ∧
    extortionRegionalStandardValid.expected ⟨500_000, 10_000_001, 50_000_000⟩ = .negated ∧
    extortionRegionalStandardValid.expected ⟨200_000, 3_000_000, 29_999_999⟩ = .negated ∧
    extortionRegionalStandardValid.expected ⟨500_000, 10_000_000, 50_000_001⟩ = .negated ∧
    -- 第一档入罪三路径 ±1 边界：标准2000元（200_000分）、50%折半1000元（100_000分，及奇数200_001分时100_000 vs 100_001分）、二年内2次 vs 3次（0分）
    art274ExtortionSentencing.expected { e0 with extortedFen := 199_999 } = (.negated, none) ∧
    art274ExtortionSentencing.expected { e0 with extortedFen := 200_000 } =
      (.established, some .upToThreeYearsDetentionOrControl) ∧
    art274ExtortionSentencing.expected
      { e0 with extortedFen := 99_999,
                aggravatingFactor := fun | .priorExtortionCriminalPenalty => .established | _ => .negated } =
      (.negated, none) ∧
    art274ExtortionSentencing.expected
      { e0 with extortedFen := 100_000,
                aggravatingFactor := fun | .priorExtortionCriminalPenalty => .established | _ => .negated } =
      (.established, some .upToThreeYearsDetentionOrControl) ∧
    art274ExtortionSentencing.expected
      { e0 with regionalStandard := oddStd, extortedFen := 100_000,
                aggravatingFactor := fun | .priorExtortionAdminPenaltyWithinOneYear => .established | _ => .negated } =
      (.negated, none) ∧
    art274ExtortionSentencing.expected
      { e0 with regionalStandard := oddStd, extortedFen := 100_001,
                aggravatingFactor := fun | .priorExtortionAdminPenaltyWithinOneYear => .established | _ => .negated } =
      (.established, some .upToThreeYearsDetentionOrControl) ∧
    art274ExtortionSentencing.expected
      { e0 with obtainedProperty := .negated, extortionCountWithinTwoYears := 2 } = (.negated, none) ∧
    art274ExtortionSentencing.expected
      { e0 with obtainedProperty := .negated, extortionCountWithinTwoYears := 3 } =
      (.established, some .upToThreeYearsDetentionOrControl) ∧
    -- 第二档与第三档标准线（3万元 = 3_000_000分，30万元 = 30_000_000分）±1 分边界
    art274ExtortionSentencing.expected { e0 with extortedFen := 2_999_999 } =
      (.established, some .upToThreeYearsDetentionOrControl) ∧
    art274ExtortionSentencing.expected { e0 with extortedFen := 3_000_000 } =
      (.established, some .threeToTenYears) ∧
    art274ExtortionSentencing.expected { e0 with extortedFen := 29_999_999 } =
      (.established, some .threeToTenYears) ∧
    art274ExtortionSentencing.expected { e0 with extortedFen := 30_000_000 } =
      (.established, some .tenYearsOrMore) ∧
    -- 第4条80%交叉相乘精确边界（hugeFloor = 30,000元 = 3_000_000分）：23,999元（2_399_900分）及差1分2_399_999分仍处第一档，24,000元（2_400_000分）升入3—10年档；而仅具第1项前科时24,000元不升档！
    art274ExtortionSentencing.expected
      { e0 with extortedFen := 2_399_900,
                aggravatingFactor := fun | .vulnerableVictim => .established | _ => .negated } =
      (.established, some .upToThreeYearsDetentionOrControl) ∧
    art274ExtortionSentencing.expected
      { e0 with extortedFen := 2_399_999,
                aggravatingFactor := fun | .vulnerableVictim => .established | _ => .negated } =
      (.established, some .upToThreeYearsDetentionOrControl) ∧
    art274ExtortionSentencing.expected
      { e0 with extortedFen := 2_400_000,
                aggravatingFactor := fun | .vulnerableVictim => .established | _ => .negated } =
      (.established, some .threeToTenYears) ∧
    art274ExtortionSentencing.expected
      { e0 with extortedFen := 2_400_000,
                aggravatingFactor := fun | .priorExtortionCriminalPenalty => .established | _ => .negated } =
      (.established, some .upToThreeYearsDetentionOrControl) ∧
    -- 第三档80%交叉相乘精确边界（especiallyHugeFloor = 30万元 = 30_000_000分）：23_999_999分处3—10年档，24万元（24_000_000分）升入10年以上档
    art274ExtortionSentencing.expected
      { e0 with extortedFen := 23_999_999,
                aggravatingFactor := fun | .severePublicSafetyOrViolentCrimeThreat => .established | _ => .negated } =
      (.established, some .threeToTenYears) ∧
    art274ExtortionSentencing.expected
      { e0 with extortedFen := 24_000_000,
                aggravatingFactor := fun | .severePublicSafetyOrViolentCrimeThreat => .established | _ => .negated } =
      (.established, some .tenYearsOrMore) ∧
    -- 解释第5条免罚资格及解释第8条罚金上下限 ±1 分边界（已获财物 2000元至2倍；未获财物 2000元至10万元）
    extortionMinorNonProsecutionEligible.expected { e0 with extortedFen := 200_000 } = .established ∧
    extortionMinorNonProsecutionEligible.expected { e0 with extortedFen := 3_000_000 } = .negated ∧
    extortionFineCompliant.expected { e0 with extortedFen := 200_000 } 199_999 = .negated ∧
    extortionFineCompliant.expected { e0 with extortedFen := 200_000 } 200_000 = .established ∧
    extortionFineCompliant.expected { e0 with extortedFen := 200_000 } 400_000 = .established ∧
    extortionFineCompliant.expected { e0 with extortedFen := 200_000 } 400_001 = .negated ∧
    extortionFineCompliant.expected
      { e0 with obtainedProperty := .negated, extortionCountWithinTwoYears := 3 } 199_999 = .negated ∧
    extortionFineCompliant.expected
      { e0 with obtainedProperty := .negated, extortionCountWithinTwoYears := 3 } 200_000 = .established ∧
    extortionFineCompliant.expected
      { e0 with obtainedProperty := .negated, extortionCountWithinTwoYears := 3 } 10_000_000 = .established ∧
    extortionFineCompliant.expected
      { e0 with obtainedProperty := .negated, extortionCountWithinTwoYears := 3 } 10_000_001 = .negated ∧
    extortionFineCompliant.expected
      { e0 with obtainedProperty := .undetermined, extortionCountWithinTwoYears := 3 } 200_000 = .undetermined ∧
    -- 高档待查与基础待查三值分支
    art274ExtortionSentencing.expected
      { e0 with extortedFen := 2_400_000,
                aggravatingFactor := fun | .mafiaOrEvilForcePretext => .undetermined | _ => .negated } =
      (.established, none) ∧
    art274ExtortionSentencing.expected
      { e0 with extortedFen := 200_000, coerciveThreatAndIllegalPossessionPurpose := .undetermined } =
      (.undetermined, none) := by
  dsimp only
  and_intros <;> decide

-- 锁定刑档序辅助函数、全部枚举映射原文存在性、解释完整性及全部主辅法源条号与款项定位，杜绝任何常数或条号漂移。
example :
    fraudSentencingRank (.negated, none) = 0 ∧
    fraudSentencingRank (.undetermined, none) = 0 ∧
    fraudSentencingRank (.established, none) = 1 ∧
    fraudSentencingRank (.established, some .upToThreeYearsDetentionOrControl) = 2 ∧
    fraudSentencingRank (.established, some .threeToTenYears) = 3 ∧
    fraudSentencingRank (.established, some .tenYearsOrMoreOrLife) = 4 ∧
    extortionSentencingRank (.negated, none) = 0 ∧
    extortionSentencingRank (.undetermined, none) = 0 ∧
    extortionSentencingRank (.established, none) = 1 ∧
    extortionSentencingRank (.established, some .upToThreeYearsDetentionOrControl) = 2 ∧
    extortionSentencingRank (.established, some .threeToTenYears) = 3 ∧
    extortionSentencingRank (.established, some .tenYearsOrMore) = 4 ∧
    fraudMinorNonProsecutionEligible.expected
      { regionalStandard := ⟨300_000, 3_000_000⟩
        deceptiveConductAndIllegalPossessionPurpose := .established
        specialStatuteOverridesArt266 := .negated
        targetsCloseRelativeProperty := .negated
        closeRelativeForgiveness := .negated
        strictlyNecessaryToProsecuteRelative := .negated
        completedFraudFen := 300_000
        approachesHugeStandard := .undetermined
        approachesEspeciallyHugeStandard := .negated
        aggravatingFactor := fun _ => .negated
        isFraudSyndicateRingleader := .established
        confessesAndRepents := .established
        minorExemptionGround := fun | .victimForgiveness => .established | _ => .negated } = .undetermined ∧
    fraudMinorNonProsecutionEligible.expected
      { regionalStandard := ⟨300_000, 3_000_000⟩
        deceptiveConductAndIllegalPossessionPurpose := .undetermined
        specialStatuteOverridesArt266 := .negated
        targetsCloseRelativeProperty := .negated
        closeRelativeForgiveness := .negated
        strictlyNecessaryToProsecuteRelative := .negated
        completedFraudFen := 300_000
        approachesHugeStandard := .negated
        approachesEspeciallyHugeStandard := .negated
        aggravatingFactor := fun _ => .negated
        isFraudSyndicateRingleader := .negated
        confessesAndRepents := .established
        minorExemptionGround := fun | .victimForgiveness => .established | _ => .negated } = .undetermined ∧
    extortionMinorNonProsecutionEligible.expected
      { regionalStandard := ⟨200_000, 3_000_000, 30_000_000⟩
        coerciveThreatAndIllegalPossessionPurpose := .established
        extortedFen := 2_400_000
        obtainedProperty := .established
        extortionCountWithinTwoYears := 1
        aggravatingFactor := fun | .mafiaOrEvilForcePretext => .undetermined | _ => .negated
        targetsCloseRelativeProperty := .negated
        closeRelativeForgiveness := .negated
        exceptionalCriminalFindingOnRelative := .negated
        victimHasFaultInOccurrence := .negated
        manifestlyMinorHarm := .negated
        confessesAndRepents := .established
        restitutionAndCompensation := .established
        minorExemptionGround := fun | .victimForgiveness => .established | _ => .negated } = .undetermined ∧
    extortionMinorNonProsecutionEligible.expected
      { regionalStandard := ⟨200_000, 3_000_000, 30_000_000⟩
        coerciveThreatAndIllegalPossessionPurpose := .undetermined
        extortedFen := 200_000
        obtainedProperty := .established
        extortionCountWithinTwoYears := 1
        aggravatingFactor := fun _ => .negated
        targetsCloseRelativeProperty := .negated
        closeRelativeForgiveness := .negated
        exceptionalCriminalFindingOnRelative := .negated
        victimHasFaultInOccurrence := .negated
        manifestlyMinorHarm := .negated
        confessesAndRepents := .established
        restitutionAndCompensation := .established
        minorExemptionGround := fun | .victimForgiveness => .established | _ => .negated } = .undetermined ∧
    [fraudCustodialTiers.reading.source,
     fraudNationalAmountBandsFen.reading.source,
     fraudRegionalStandardValid.reading.source,
     fraudAggravatingFactors.reading.source,
     fraudMinorExemptionGrounds.reading.source,
     fraudEscalationPlotQualifies.reading.source,
     fraudCloseRelativeSafeHarbor.reading.source,
     fraudCloseRelativeLeniency.reading.source,
     art266CompletedFraudSentencing.reading.source,
     fraudMinorNonProsecutionEligible.reading.source,
     art266AttemptedFraudSentencing.reading.source,
     fraudCompletionModes.reading.source,
     fraudMixedCompletionResolution.reading.source,
     fraudAssistanceKinds.reading.source,
     fraudKnowingAssistanceAccomplice.reading.source,
     art279CustodialTiers.reading.source,
     fraudCompetitionCharges.reading.source,
     fraudImpersonationCompetition.reading.source,
     fraudSeizedReturnModes.reading.source,
     fraudSeizedReturnRule.reading.source,
     fraudClawbackGrounds.reading.source,
     fraudThirdPartyClawback.reading.source,
     extortionCustodialTiers.reading.source,
     extortionNationalAmountBandsFen.reading.source,
     extortionRegionalStandardValid.reading.source,
     extortionAggravatingFactors.reading.source,
     extortionEscalationFactors.reading.source,
     extortionMinorExemptionGrounds.reading.source,
     extortionHalfEntryQualifies.reading.source,
     extortionRepeatedQualifies.reading.source,
     extortionEightyPercentEscalation.reading.source,
     extortionCloseRelativeSafeHarbor.reading.source,
     extortionVictimFaultNonCrimeAndLeniency.reading.source,
     art274ExtortionSentencing.reading.source,
     extortionMinorNonProsecutionEligible.reading.source,
     extortionAssistanceKinds.reading.source,
     extortionKnowingAssistanceAccomplice.reading.source,
     extortionFineCompliant.reading.source].map (fun s => (s.provision.article, s.provision.paragraph)) =
    [(266, "1"), (1, "1"), (1, "2"), (2, "1"), (3, "1"), (2, "2"), (4, "1"), (4, "2"),
     (266, "1"), (3, "1"), (5, "1"), (6, "1"), (6, "1"), (7, "1"), (7, "1"), (279, "1"),
     (8, "1"), (8, "1"), (9, "1"), (9, "1"), (10, "1"), (10, "1"),
     (274, "1"), (1, "1"), (1, "2"), (2, "1"), (4, "1"), (5, "1"), (2, "1"), (3, "1"),
     (4, "1"), (6, "1"), (6, "2"), (274, "1"), (5, "1"), (7, "1"), (7, "1"), (8, "1")] ∧
    (fraudRegionalStandardValid.supporting ++
     fraudAggravatingFactors.supporting ++
     fraudMinorExemptionGrounds.supporting ++
     fraudEscalationPlotQualifies.supporting ++
     fraudCloseRelativeSafeHarbor.supporting ++
     fraudCloseRelativeLeniency.supporting ++
     art266CompletedFraudSentencing.supporting ++
     fraudMinorNonProsecutionEligible.supporting ++
     art266AttemptedFraudSentencing.supporting ++
     fraudMixedCompletionResolution.supporting ++
     fraudKnowingAssistanceAccomplice.supporting ++
     fraudImpersonationCompetition.supporting ++
     fraudClawbackGrounds.supporting ++
     fraudThirdPartyClawback.supporting ++
     extortionRegionalStandardValid.supporting ++
     extortionAggravatingFactors.supporting ++
     extortionEscalationFactors.supporting ++
     extortionMinorExemptionGrounds.supporting ++
     extortionVictimFaultNonCrimeAndLeniency.supporting ++
     art274ExtortionSentencing.supporting ++
     extortionMinorNonProsecutionEligible.supporting ++
     extortionKnowingAssistanceAccomplice.supporting ++
     extortionFineCompliant.supporting).map (fun s => (s.provision.article, s.provision.paragraph)) =
    [(1, "1"),
     (2, "1.1"), (2, "1.2"), (2, "1.3"), (2, "1.4"), (2, "1.5"),
     (3, "1.1"), (3, "1.2"), (3, "1.3"), (3, "1.4"), (3, "1.5"),
     (2, "1"), (26, "1"),
     (4, "2"),
     (4, "1"),
     (1, "1"), (1, "2"), (2, "2"), (4, "1"),
     (37, "1"), (266, "1"),
     (5, "2"), (5, "2.1"), (5, "2.2"), (5, "2.3"), (5, "3"), (23, "2"), (266, "1"),
     (266, "1"),
     (25, "1"),
     (266, "1"), (279, "1"),
     (10, "1.1"), (10, "1.2"), (10, "1.3"), (10, "1.4"),
     (10, "2"),
     (1, "1"),
     (2, "1.1"), (2, "1.2"), (2, "1.3"), (2, "1.4"), (2, "1.5"), (2, "1.6"), (2, "1.7"),
     (2, "1.3"), (2, "1.4"), (2, "1.5"), (2, "1.6"), (2, "1.7"),
     (5, "1.1"), (5, "1.2"), (5, "1.3"), (5, "1.4"),
     (6, "1"),
     (1, "1"), (1, "2"), (2, "1"), (3, "1"), (4, "1"), (6, "1"), (6, "2"),
     (274, "1"),
     (25, "1"),
     (274, "1")] := by
  decide

end CnLaw.Semantics.Criminal.GeneralProvisions.FraudAndExtortion
