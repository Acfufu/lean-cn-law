import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国刑法》第五章侵犯财产罪之抢劫、抢夺、聚众哄抢与转化型抢劫（第263、267、268、269条及第232条并罚衔接）

版本：2023-12-29 第十四届全国人大常委会第七次会议《中华人民共和国刑法修正案（十二）》修正、
2024-03-01 施行现行有效文本（`cn_08_001`，版别 `"2024-03-01"`，与仓库固定语料镜像一致），
并结合以下三件现行有效刑事司法解释/批复逐字锚定解释边界：
- 《最高人民法院关于审理抢劫案件具体应用法律若干问题的解释》（`fashi_2000_35`，`"2000-11-28"`，第1至6条）；
- 《最高人民法院关于抢劫过程中故意杀人案件如何定罪问题的批复》（`fashi_2001_16`，`"2001-05-26"`，全文两段）；
- 《最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释》（`fashi_2013_25`，`"2013-11-18"`，第1至6条）。

阅读与核验导航：
1. **共用自由刑档位、整月边界与财产刑配置**：统一建模“三年以下有期徒刑、拘役或者管制”“三年以上十年以下有期徒刑”
   “十年以上有期徒刑或者无期徒刑”“十年以上有期徒刑、无期徒刑或者死刑”四档自由刑及三类财产刑配置；
2. **第263条抢劫罪基础档与八类加重情形及《抢劫解释》除外边界**：逐项核验入户抢劫（排除非隔离营业场所营业时间进入，
   吸纳入户盗窃被发现当场暴力转化）、在公共交通工具上抢劫（涵盖大、中型出租车及拦截运营车辆，排除小型出租车）、
   抢劫银行或者其他金融机构（含正在使用中的运钞车，排除非运营空车及非机构资金）、抢劫数额巨大（参照各地盗窃罪数额巨大
   三万元至十万元幅度）、持枪抢劫（真枪使用或显示，排除假枪及未使用的隐匿携带），以及抢劫前/中杀人定一罪与抢劫后为灭口杀人
   按抢劫罪与第232条故意杀人罪数罪并罚的分流；
3. **第267条抢夺罪省际数额幅度、50%折半入罪与升档及两类抢劫转化路径**：使用整数“分”（`1` 元 = `100` 分）与交叉相乘
   （`thresholdFen ≤ 2 * amountFen`，零除法截断）刻画 `100_000..300_000`、`3_000_000..8_000_000`、
   `20_000_000..40_000_000` 分三档省际合法区间、第2条十项情形50%折半入罪、第3至4条仅限第2条第（三）至（十）项触发的
   50%折半升档（严格区分第（一）（二）项前科劣迹仅降入罪门槛而不跨档升格），并衔接第267条第2款“携带凶器抢夺”二元标准与
   `法释〔2013〕25号` 第6条驾驶车辆强行夺取、逼挤撞击、放任轻伤以上转定抢劫罪；
4. **第268条聚众哄抢罪主体限缩与十年封顶双档必并罚金**：严格限定首要分子与积极参加者承担刑事责任（排除一般追随参加者），
   核验两档均须并处罚金且最高法定有期徒刑封顶十年；
5. **第269条事后转化型抢劫罪**：核验“犯盗窃、诈骗、抢夺罪”三类法定前行为、“窝藏赃物、抗拒抓捕、毁灭罪证”三类法定目的、
   “当场”时空连接与“使用暴力或者以暴力相威胁”四要件合取，证明即使未达常规数额较大门槛但依法具备转化前提的前行为（如50%折半
   入罪抢夺或零数额入户盗窃），一旦满足当场暴力/威胁要件即跃升至第263条三年以上（入户盗窃转化更直达十年以上）法定刑底线。

模型边界：每次仅针对同一行为人与同一组行为事实做三值要件核验（`.established` / `.negated` / `.undetermined`）
及法定刑幅度路由；共同犯罪主从犯区分、未遂从轻减轻、自首立功及第69条数罪并罚具体合并刑期由总则专题与个案证据另核。
-/

namespace CnLaw.Semantics.Criminal.GeneralProvisions.RobberyAndSnatching
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值逻辑析取确证充要引理，供各条复合要件化简"]
private theorem or_established_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值列表存在确证判定：任一元素确证即确证，全否定即否定，否则未决"]
private def anyStatus : List FactStatus → FactStatus
  | [] => .negated
  | x :: xs => x.or (anyStatus xs)

@[legal_auxiliary "三值列表存在确证充要引理"]
private theorem anyStatus_eq_established_iff : ∀ (xs : List FactStatus),
    anyStatus xs = .established ↔ ∃ x ∈ xs, x = .established
  | [] => by simp [anyStatus]
  | x :: xs => by
    simp only [anyStatus, or_established_iff, List.mem_cons, exists_eq_or_imp]
    rw [anyStatus_eq_established_iff xs]

@[legal_auxiliary "三值列表全否定充要引理"]
private theorem anyStatus_eq_negated_iff : ∀ (xs : List FactStatus),
    anyStatus xs = .negated ↔ ∀ x ∈ xs, x = .negated
  | [] => by simp [anyStatus]
  | x :: xs => by
    simp only [anyStatus, FactStatus.or_eq_negated_iff, List.mem_cons, forall_eq_or_imp]
    rw [anyStatus_eq_negated_iff xs]

/-! ## 一、共用自由刑档位、整月上下限与财产刑配置 -/

/-- 第263、267、268、232条涉及的四档自由刑/生命刑法定幅度。 -/
@[legal_model, legal_non_action] inductive PropertyCustodialTier where
  | upToThreeYearsControlOrDetention
  | threeToTenYears
  | tenYearsOrMoreOrLife
  | tenYearsOrMoreLifeOrDeath
  deriving DecidableEq, Repr

@[legal_model] def propertyCustodialTiers : LegalModel (List PropertyCustodialTier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 267 "1"
        "抢夺公私财物，数额较大的，或者多次抢夺的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；数额巨大或者有其他严重情节的，处三年以上十年以下有期徒刑，并处罚金；数额特别巨大或者有其他特别严重情节的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 263 "1"
        "以暴力、胁迫或者其他方法抢劫公私财物的，处三年以上十年以下有期徒刑，并处罚金；有下列情形之一的，处十年以上有期徒刑、无期徒刑或者死刑，并处罚金或者没收财产：",
        .relatedProvision, "第263条基础档三至十年有期徒刑与加重档十年以上有期徒刑、无期徒刑或者死刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 268 "1"
        "聚众哄抢公私财物，数额较大或者有其他严重情节的，对首要分子和积极参加的，处三年以下有期徒刑、拘役或者管制，并处罚金；数额巨大或者有其他特别严重情节的，处三年以上十年以下有期徒刑，并处罚金。",
        .relatedProvision, "第268条两档自由刑幅度。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 232 "1"
        "故意杀人的，处死刑、无期徒刑或者十年以上有期徒刑；情节较轻的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "抢劫后灭口数罪并罚衔接的第232条故意杀人罪两档主刑。"⟩]
     methods := [.literal, .systematic]
     conclusion := "四档主刑依次覆盖三年以下（含拘役、管制）、三年以上十年以下、十年以上或无期徒刑、十年以上或无期徒刑或死刑。"
     scopeNote := "仅表征分则条文主刑档位；有期徒刑单罪十五年封顶及总则下限另依刑法总则第45条等核定。" },
   [.upToThreeYearsControlOrDetention,
    .threeToTenYears,
    .tenYearsOrMoreOrLife,
    .tenYearsOrMoreLifeOrDeath]⟩

@[legal_model] def propertyCustodialTierTerms :
    LegalModel.EnumerationMapping propertyCustodialTiers :=
  { entries := [
      ("处三年以下有期徒刑、拘役或者管制", [.upToThreeYearsControlOrDetention]),
      ("处三年以上十年以下有期徒刑", [.threeToTenYears]),
      ("处十年以上有期徒刑或者无期徒刑", [.tenYearsOrMoreOrLife]),
      ("处十年以上有期徒刑、无期徒刑或者死刑", [.tenYearsOrMoreLifeOrDeath])] }

/-- 第263、267、268条规定的三类附加财产刑适用方式（第232条无财产刑明文，以 `none` 表示）。 -/
@[legal_model, legal_non_action] inductive PropertyPenaltyMode where
  | concurrentOrStandaloneFine
  | mandatoryConcurrentFine
  | concurrentFineOrConfiscation
  deriving DecidableEq, Repr

@[legal_model] def propertyPenaltyModes : LegalModel (List PropertyPenaltyMode) :=
  ⟨{ source := propertyCustodialTiers.reading.source
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 263 "1"
        "以暴力、胁迫或者其他方法抢劫公私财物的，处三年以上十年以下有期徒刑，并处罚金；有下列情形之一的，处十年以上有期徒刑、无期徒刑或者死刑，并处罚金或者没收财产：",
        .relatedProvision, "第263条基础档并处罚金、加重档并处罚金或者没收财产。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 268 "1"
        "聚众哄抢公私财物，数额较大或者有其他严重情节的，对首要分子和积极参加的，处三年以下有期徒刑、拘役或者管制，并处罚金；数额巨大或者有其他特别严重情节的，处三年以上十年以下有期徒刑，并处罚金。",
        .relatedProvision, "第268条两档均须并处罚金。"⟩]
     methods := [.literal]
     conclusion := "财产刑分为并处或者单处罚金、并处罚金、并处罚金或者没收财产三类法定配置。"
     scopeNote := "仅记录条文明定的财产刑附加/单处结构，具体罚金数额另依司法解释与总则核定。" },
   [.concurrentOrStandaloneFine,
    .mandatoryConcurrentFine,
    .concurrentFineOrConfiscation]⟩

@[legal_model] def propertyPenaltyModeTerms :
    LegalModel.EnumerationMapping propertyPenaltyModes :=
  { entries := [
      ("并处或者单处罚金", [.concurrentOrStandaloneFine]),
      ("并处罚金", [.mandatoryConcurrentFine]),
      ("并处罚金或者没收财产", [.concurrentFineOrConfiscation])] }

/-- 各主刑档位对应的有期徒刑/拘役/管制整月数下限与可选整月数上限：
`none` 表示分则本条未写明有期徒刑具体上限（受总则第45条约束，且可升至无期徒刑或死刑）。 -/
@[legal_model] def fixedTermMonthBounds :
    LegalModel (PropertyCustodialTier → Nat × Option Nat) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 263 "1"
        "以暴力、胁迫或者其他方法抢劫公私财物的，处三年以上十年以下有期徒刑，并处罚金；有下列情形之一的，处十年以上有期徒刑、无期徒刑或者死刑，并处罚金或者没收财产："
     supporting := [
       ⟨propertyCustodialTiers.reading.source, .relatedProvision, "第267条第1款三年以下、三至十年、十年以上三档。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 268 "1"
        "聚众哄抢公私财物，数额较大或者有其他严重情节的，对首要分子和积极参加的，处三年以下有期徒刑、拘役或者管制，并处罚金；数额巨大或者有其他特别严重情节的，处三年以上十年以下有期徒刑，并处罚金。",
        .relatedProvision, "第268条三年以下与三至十年两档。"⟩]
     methods := [.literal]
     conclusion := "三年对应36个整月，十年对应120个整月；以上、以下依刑法第99条均含本数。"
     scopeNote := "仅检验定期自由刑整月边界；无期徒刑与死刑许可性由独立函数核对。"
     assumptions := ["三年以下档以0至36个月兼容单处罚金及短期自由刑；十年以上档在分则层面记下限120个月、上限开放。"] },
   fun
   | .upToThreeYearsControlOrDetention => (0, some 36)
   | .threeToTenYears => (36, some 120)
   | .tenYearsOrMoreOrLife => (120, none)
   | .tenYearsOrMoreLifeOrDeath => (120, none)⟩

/-- 核对给定整月数是否落入指定主刑档位的定期自由刑幅度内。 -/
@[legal_model] def fixedTermMonthsWithinTier :
    LegalModel (PropertyCustodialTier → Nat → Bool) :=
  ⟨{ source := fixedTermMonthBounds.reading.source
     supporting := [⟨propertyCustodialTiers.reading.source, .relatedProvision, "第267条第1款三档整月区间校验。"⟩]
     methods := [.literal]
     conclusion := "给定整月数须不低于该档下限，且在该档设有分则上限时不超过该上限。"
     scopeNote := "仅校验定期刑整月数；无期徒刑或死刑适用另见 `tierAllowsLifeAndDeath`。" },
   fun tier months =>
     let bounds := fixedTermMonthBounds.expected tier
     match bounds.2 with
     | some hi => decide (bounds.1 ≤ months ∧ months ≤ hi)
     | none => decide (bounds.1 ≤ months)⟩

/-- 各主刑档位是否允许判处无期徒刑与死刑（`(允许无期徒刑, 允许死刑)`）。 -/
@[legal_model] def tierAllowsLifeAndDeath :
    LegalModel (PropertyCustodialTier → Bool × Bool) :=
  ⟨{ source := fixedTermMonthBounds.reading.source
     supporting := [
       ⟨propertyCustodialTiers.reading.source, .relatedProvision, "第267条第1款最高档为无期徒刑，不含死刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 232 "1"
        "故意杀人的，处死刑、无期徒刑或者十年以上有期徒刑；情节较轻的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "第232条重档亦允许无期徒刑与死刑。"⟩]
     methods := [.literal, .systematic]
     conclusion := "仅十年以上两档允许无期徒刑，且唯有第263条加重档（及第232条基本档）允许死刑；抢夺罪最高档不含死刑，聚众哄抢罪两档均不含无期徒刑与死刑。"
     scopeNote := "死刑具体适用另须受刑法总则第48、49条限制。" },
   fun
   | .upToThreeYearsControlOrDetention => (false, false)
   | .threeToTenYears => (false, false)
   | .tenYearsOrMoreOrLife => (true, false)
   | .tenYearsOrMoreLifeOrDeath => (true, true)⟩

/-- 法定刑幅度组合（主刑档位 + 可选附加/单处财产刑方式）。 -/
@[legal_model] structure SentenceBand where
  custodial : PropertyCustodialTier
  propertyPenalty : Option PropertyPenaltyMode
  deriving DecidableEq, Repr

theorem fixedTermMonthBounds_and_lifeDeath_edges :
    fixedTermMonthBounds.expected .upToThreeYearsControlOrDetention = (0, some 36) ∧
    fixedTermMonthBounds.expected .threeToTenYears = (36, some 120) ∧
    fixedTermMonthBounds.expected .tenYearsOrMoreOrLife = (120, none) ∧
    fixedTermMonthBounds.expected .tenYearsOrMoreLifeOrDeath = (120, none) ∧
    fixedTermMonthsWithinTier.expected .upToThreeYearsControlOrDetention 0 = true ∧
    fixedTermMonthsWithinTier.expected .upToThreeYearsControlOrDetention 36 = true ∧
    fixedTermMonthsWithinTier.expected .upToThreeYearsControlOrDetention 37 = false ∧
    fixedTermMonthsWithinTier.expected .threeToTenYears 35 = false ∧
    fixedTermMonthsWithinTier.expected .threeToTenYears 36 = true ∧
    fixedTermMonthsWithinTier.expected .threeToTenYears 120 = true ∧
    fixedTermMonthsWithinTier.expected .threeToTenYears 121 = false ∧
    fixedTermMonthsWithinTier.expected .tenYearsOrMoreOrLife 119 = false ∧
    fixedTermMonthsWithinTier.expected .tenYearsOrMoreOrLife 120 = true ∧
    fixedTermMonthsWithinTier.expected .tenYearsOrMoreLifeOrDeath 119 = false ∧
    fixedTermMonthsWithinTier.expected .tenYearsOrMoreLifeOrDeath 120 = true ∧
    tierAllowsLifeAndDeath.expected .upToThreeYearsControlOrDetention = (false, false) ∧
    tierAllowsLifeAndDeath.expected .threeToTenYears = (false, false) ∧
    tierAllowsLifeAndDeath.expected .tenYearsOrMoreOrLife = (true, false) ∧
    tierAllowsLifeAndDeath.expected .tenYearsOrMoreLifeOrDeath = (true, true) := by
  decide

theorem fixedTermMonthsWithinTier_iff (tier : PropertyCustodialTier) (months : Nat) :
    fixedTermMonthsWithinTier.expected tier months = true ↔
      (fixedTermMonthBounds.expected tier).1 ≤ months ∧
      match (fixedTermMonthBounds.expected tier).2 with
      | some hi => months ≤ hi
      | none => True := by
  cases tier <;>
    dsimp only [fixedTermMonthsWithinTier, fixedTermMonthBounds] <;>
    simp

/-! ## 二、第263条抢劫罪、八项法定加重情形、《抢劫解释》（法释〔2000〕35号）与抢劫杀人批复（法释〔2001〕16号） -/

/-- 第263条抢劫罪的三类法定强制手段。 -/
@[legal_model, legal_non_action] inductive RobberyMeans where
  | violence
  | coercion
  | otherMethod
  deriving DecidableEq, Repr

@[legal_model] def robberyMeansList : LegalModel (List RobberyMeans) :=
  ⟨{ source := fixedTermMonthBounds.reading.source
     methods := [.literal]
     conclusion := "抢劫罪客观手段涵盖暴力、胁迫或者其他令被害人不能、不敢或不知反抗的方法。"
     scopeNote := "麻醉、灌醉等压制反抗手段归入其他方法；具体事实由外部证据核定。" },
   [.violence, .coercion, .otherMethod]⟩

@[legal_model] def robberyMeansTerms : LegalModel.EnumerationMapping robberyMeansList :=
  { entries := [
      ("暴力", [.violence]),
      ("胁迫", [.coercion]),
      ("其他方法", [.otherMethod])] }

/-- 第263条第1款第（一）至（八）项八类法定结果/情节加重情形。 -/
@[legal_model, legal_non_action] inductive RobberyAggravation where
  | item1_householdRobbery
  | item2_publicTransportRobbery
  | item3_bankOrFinancialInstitutionRobbery
  | item4_repeatedOrHugeAmountRobbery
  | item5_causingSeriousInjuryOrDeath
  | item6_impersonatingMilitaryOrPolice
  | item7_armedWithFirearmRobbery
  | item8_militaryOrDisasterReliefMaterials
  deriving DecidableEq, Repr

@[legal_model] def robberyAggravations : LegalModel (List RobberyAggravation) :=
  ⟨{ source := fixedTermMonthBounds.reading.source
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 263 "1.1" "（一）入户抢劫的；",
        .relatedProvision, "第263条第1项入户抢劫。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 263 "1.2" "（二）在公共交通工具上抢劫的；",
        .relatedProvision, "第263条第2项在公共交通工具上抢劫。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 263 "1.3" "（三）抢劫银行或者其他金融机构的；",
        .relatedProvision, "第263条第3项抢劫银行或者其他金融机构。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 263 "1.4" "（四）多次抢劫或者抢劫数额巨大的；",
        .relatedProvision, "第263条第4项多次抢劫或者抢劫数额巨大。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 263 "1.5" "（五）抢劫致人重伤、死亡的；",
        .relatedProvision, "第263条第5项抢劫致人重伤、死亡。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 263 "1.6" "（六）冒充军警人员抢劫的；",
        .relatedProvision, "第263条第6项冒充军警人员抢劫。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 263 "1.7" "（七）持枪抢劫的；",
        .relatedProvision, "第263条第7项持枪抢劫。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 263 "1.8" "（八）抢劫军用物资或者抢险、救灾、救济物资的。",
        .relatedProvision, "第263条第8项抢劫军用物资或者抢险、救灾、救济物资。"⟩]
     methods := [.literal]
     conclusion := "八项法定加重情形任一成立即升入十年以上有期徒刑、无期徒刑或者死刑，并处罚金或者没收财产。"
     scopeNote := "各项具体解释边界另依《最高人民法院关于审理抢劫案件具体应用法律若干问题的解释》核验。" },
   [.item1_householdRobbery,
    .item2_publicTransportRobbery,
    .item3_bankOrFinancialInstitutionRobbery,
    .item4_repeatedOrHugeAmountRobbery,
    .item5_causingSeriousInjuryOrDeath,
    .item6_impersonatingMilitaryOrPolice,
    .item7_armedWithFirearmRobbery,
    .item8_militaryOrDisasterReliefMaterials]⟩

@[legal_model] def robberyAggravationTerms :
    LegalModel.EnumerationMapping robberyAggravations :=
  { entries := [
      ("入户抢劫", [.item1_householdRobbery]),
      ("在公共交通工具上抢劫", [.item2_publicTransportRobbery]),
      ("抢劫银行或者其他金融机构", [.item3_bankOrFinancialInstitutionRobbery]),
      ("多次抢劫或者抢劫数额巨大", [.item4_repeatedOrHugeAmountRobbery]),
      ("抢劫致人重伤、死亡", [.item5_causingSeriousInjuryOrDeath]),
      ("冒充军警人员抢劫", [.item6_impersonatingMilitaryOrPolice]),
      ("持枪抢劫", [.item7_armedWithFirearmRobbery]),
      ("抢劫军用物资或者抢险、救灾、救济物资", [.item8_militaryOrDisasterReliefMaterials])] }

/-- `法释〔2000〕35号` 第1条“入户抢劫”要件事实：
涵盖供他人家庭生活功能、与外界相对隔离性（营业时间内未隔离的商住混用店铺该项为 `.negated`）、
入户目的合法/非法路径（为实施抢劫而进入，或入户盗窃被发现当场使用暴力/以暴力相威胁）及户内实施强制行为。 -/
@[legal_model] structure HouseholdRobberyFacts where
  familyLivingResidence : FactStatus
  relativelyIsolatedFromOutside : FactStatus
  enteredWithRobberyIntent : FactStatus
  enteredForTheftAndUsedForceOnTheSpotWhenDiscovered : FactStatus
  robberyOrConvertedForceInside : FactStatus

/-- `法释〔2000〕35号` 第1条第1款与第2款“入户抢劫”认定规则。 -/
@[legal_model] def qualifiesHouseholdRobbery :
    LegalModel (HouseholdRobberyFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2000_35" "最高人民法院关于审理抢劫案件具体应用法律若干问题的解释",
        "2000-11-28", 1, "1"⟩,
        "刑法第二百六十三条第（一）项规定的“入户抢劫”，是指为实施抢劫行为而进入他人生活的与外界相对隔离的住所，包括封闭的院落、牧民的帐篷、渔民作为家庭生活场所的渔船、为生活租用的房屋等进行抢劫的行为。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2000_35" "最高人民法院关于审理抢劫案件具体应用法律若干问题的解释",
          "2000-11-28", 1, "2"⟩,
        "对于入户盗窃，因被发现而当场使用暴力或者以暴力相威胁的行为，应当认定为入户抢劫。"⟩,
        .authoritativeInterpretation, "入户盗窃被发现当场使用暴力或以暴力相威胁转化为入户抢劫。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 263 "1.1" "（一）入户抢劫的；",
        .relatedProvision, "刑法第263条第1项入户抢劫法定加重条款。"⟩]
     methods := [.literal, .systematic]
     conclusion := "入户抢劫须同时具备家庭生活功能、与外界相对隔离性、入户抢劫目的（或入户盗窃被发现当场使用暴力/威胁）以及户内实施抢劫/转化暴力；营业时间进入未与外界隔离的商住两用门店或合法入户后临时起意均不成立入户抢劫。"
     scopeNote := "不成立入户抢劫的，若符合第263条基本犯要件仍按普通抢劫罪定罪。"
     externalFacts := ["场所家庭生活功能、与外界相对隔离状态、进入目的及户内当场暴力或威胁事实。"] },
   fun h =>
     FactStatus.all [
       h.familyLivingResidence,
       h.relativelyIsolatedFromOutside,
       h.enteredWithRobberyIntent.or h.enteredForTheftAndUsedForceOnTheSpotWhenDiscovered,
       h.robberyOrConvertedForceInside]⟩

/-- `法释〔2000〕35号` 第2条明文列举的五类从事旅客运输的机动公共交通工具（注意明文限定“大、中型出租车”，不含小型出租车）。 -/
@[legal_model, legal_non_action] inductive PublicTransportVehicle where
  | publicBus
  | largeOrMediumTaxi
  | train
  | ship
  | aircraft
  deriving DecidableEq, Repr

@[legal_model] def publicTransportVehicles : LegalModel (List PublicTransportVehicle) :=
  ⟨{ source := ⟨⟨.pending "fashi_2000_35" "最高人民法院关于审理抢劫案件具体应用法律若干问题的解释",
        "2000-11-28", 2, "1"⟩,
        "刑法第二百六十三条第（二）项规定的“在公共交通工具上抢劫”，既包括在从事旅客运输的各种公共汽车，大、中型出租车，火车，船只，飞机等正在运营中的机动公共交通工具上对旅客、司售、乘务人员实施的抢劫，也包括对运行途中的机动公共交通工具加以拦截后，对公共交通工具上的人员实施的抢劫。"⟩
     methods := [.literal]
     conclusion := "司法解释明列公共汽车、大中型出租车、火车、船只、飞机五类从事旅客运输的机动公共交通工具，刻意将小型出租车排除在公共交通工具范围之外。"
     scopeNote := "其他未列名但确属从事公共旅客运输且正在运营中的机动公共交通工具（如城市轨道交通列车）另由开放字段核定；小型出租车不具有不特定多数人公共载客属性，不得归入。" },
   [.publicBus, .largeOrMediumTaxi, .train, .ship, .aircraft]⟩

@[legal_model] def publicTransportVehicleTerms :
    LegalModel.EnumerationMapping publicTransportVehicles :=
  { entries := [
      ("公共汽车", [.publicBus]),
      ("大、中型出租车", [.largeOrMediumTaxi]),
      ("火车", [.train]),
      ("船只", [.ship]),
      ("飞机", [.aircraft])] }

/-- `法释〔2000〕35号` 第2条规定的两类“在公共交通工具上抢劫”行为形态（车船机内直接实施 vs. 运行途中拦截后对车上人员实施）。 -/
@[legal_model, legal_non_action] inductive PublicTransportRobberyMode where
  | onBoardAgainstPassengersOrCrew
  | interceptEnRouteAgainstOccupants
  deriving DecidableEq, Repr

@[legal_model] def publicTransportRobberyModes :
    LegalModel (List PublicTransportRobberyMode) :=
  ⟨{ source := publicTransportVehicles.reading.source
     methods := [.literal]
     conclusion := "既包括在正在运营中的机动公共交通工具上对旅客、司售、乘务人员实施抢劫，也包括对运行途中的机动公共交通工具加以拦截后对车上人员实施抢劫。"
     scopeNote := "停运检修或非载客空驶状态下针对外部人员的抢劫不适用本项。" },
   [.onBoardAgainstPassengersOrCrew, .interceptEnRouteAgainstOccupants]⟩

@[legal_model] def publicTransportRobberyModeTerms :
    LegalModel.EnumerationMapping publicTransportRobberyModes :=
  { entries := [
      ("对旅客、司售、乘务人员实施的抢劫", [.onBoardAgainstPassengersOrCrew]),
      ("加以拦截后，对公共交通工具上的人员实施的抢劫", [.interceptEnRouteAgainstOccupants])] }

/-- `法释〔2000〕35号` 第2条“在公共交通工具上抢劫”事实记录。 -/
@[legal_model] structure PublicTransportRobberyFacts where
  enumeratedVehicle : PublicTransportVehicle → FactStatus
  otherOperatingMotorPublicTransport : FactStatus
  inOperationForPassengerTransport : FactStatus
  mode : PublicTransportRobberyMode → FactStatus

/-- `法释〔2000〕35号` 第2条“在公共交通工具上抢劫”认定规则。 -/
@[legal_model] def qualifiesPublicTransportRobbery :
    LegalModel (PublicTransportRobberyFacts → FactStatus) :=
  ⟨{ source := publicTransportVehicles.reading.source
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 263 "1.2" "（二）在公共交通工具上抢劫的；",
        .relatedProvision, "刑法第263条第2项在公共交通工具上抢劫法定加重条款。"⟩]
     methods := [.literal, .systematic]
     conclusion := "须同时属于法定机动公共交通工具（明列五类或其他机动公共客运工具，不含小型出租车）、处于正在运营或运行途中载客状态，并采用车上直接实施或途中拦截后针对车上人员实施二形态之一。"
     scopeNote := "小型出租车上抢劫司乘人员按普通抢劫罪（或具备其他加重项时按其他项）处理。"
     externalFacts := ["交通工具类别（大中型抑或小型出租车）、是否处于运营载客途中及侵害对象。" ] },
   fun p =>
     let vehicleOk :=
       anyStatus [
         p.enumeratedVehicle .publicBus,
         p.enumeratedVehicle .largeOrMediumTaxi,
         p.enumeratedVehicle .train,
         p.enumeratedVehicle .ship,
         p.enumeratedVehicle .aircraft,
         p.otherOperatingMotorPublicTransport]
     let modeOk :=
       (p.mode .onBoardAgainstPassengersOrCrew).or
       (p.mode .interceptEnRouteAgainstOccupants)
     FactStatus.all [vehicleOk, p.inOperationForPassengerTransport, modeOk]⟩

/-- `法释〔2000〕35号` 第3条“抢劫银行或者其他金融机构”事实记录。 -/
@[legal_model] structure FinancialRobberyFacts where
  targetsInstitutionOperatingFundsSecuritiesOrClientFunds : FactStatus
  targetsArmoredCashVehicle : FactStatus
  armoredVehicleInUse : FactStatus

/-- `法释〔2000〕35号` 第3条第1款与第2款“抢劫银行或者其他金融机构”认定规则。 -/
@[legal_model] def qualifiesFinancialInstitutionRobbery :
    LegalModel (FinancialRobberyFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2000_35" "最高人民法院关于审理抢劫案件具体应用法律若干问题的解释",
        "2000-11-28", 3, "1"⟩,
        "刑法第二百六十三条第（三）项规定的“抢劫银行或者其他金融机构”，是指抢劫银行或者其他金融机构的经营资金、有价证券和客户的资金等。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2000_35" "最高人民法院关于审理抢劫案件具体应用法律若干问题的解释",
          "2000-11-28", 3, "2"⟩,
        "抢劫正在使用中的银行或者其他金融机构的运钞车的，视为“抢劫银行或者其他金融机构”。"⟩,
        .authoritativeInterpretation, "抢劫正在使用中的运钞车拟制为抢劫银行或者其他金融机构。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 263 "1.3" "（三）抢劫银行或者其他金融机构的；",
        .relatedProvision, "刑法第263条第3项法定加重条款。"⟩]
     methods := [.literal, .systematic]
     conclusion := "抢劫银行或其他金融机构的经营资金、有价证券和客户资金等，或抢劫正在使用中的金融机构运钞车，成立本项加重；仅抢劫办公用品或非正在使用中的运钞车不成立本项。"
     scopeNote := "客观侵害标的与运钞车是否处于使用状态分别核定。"
     externalFacts := ["被抢财物是否属金融机构经营资金/有价证券/客户资金、是否针对正在使用中的运钞车。"] },
   fun b =>
     b.targetsInstitutionOperatingFundsSecuritiesOrClientFunds.or
       (b.targetsArmoredCashVehicle.and b.armoredVehicleInUse)⟩

/-- `法释〔2000〕35号` 第4条“抢劫数额巨大”参照各地盗窃罪“数额巨大”标准（三万元至十万元以上，即 `3_000_000..10_000_000` 分）核定：
若传入的地方标准超出全国法定授权区间 `[3_000_000, 10_000_000]` 分，保留 `.undetermined`。 -/
@[legal_model] def qualifiesHugeRobberyAmount :
    LegalModel (Nat → Nat → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2000_35" "最高人民法院关于审理抢劫案件具体应用法律若干问题的解释",
        "2000-11-28", 4, "1"⟩,
        "刑法第二百六十三条第（四）项规定的“抢劫数额巨大”的认定标准，参照各地确定的盗窃罪数额巨大的认定标准执行。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2013_8" "最高人民法院、最高人民检察院关于办理盗窃刑事案件适用法律若干问题的解释",
          "2013-04-02", 1, "1"⟩,
        "盗窃公私财物价值一千元至三千元以上、三万元至十万元以上、三十万元至五十万元以上的，应当分别认定为刑法第二百六十四条规定的“数额较大”、“数额巨大”、“数额特别巨大”。"⟩,
        .authoritativeInterpretation, "现行盗窃罪数额巨大全国幅度为三万元至十万元以上。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 263 "1.4" "（四）多次抢劫或者抢劫数额巨大的；",
        .relatedProvision, "刑法第263条第4项抢劫数额巨大法定加重条款。"⟩]
     methods := [.literal, .systematic]
     conclusion := "在各地依法确定的三万元至十万元（3_000_000至10_000_000分）盗窃数额巨大标准内，抢劫数额达到该地方标准的即成立抢劫数额巨大。"
     scopeNote := "地方标准参数越出3万元至10万元法定幅度时返回 `.undetermined`，不擅自代填固定值。"
     externalFacts := ["案件管辖地高院、检察院确定的盗窃数额巨大标准（分）及实际抢劫数额（分）。"] },
   fun localTheftHugeFloorFen robberyAmountFen =>
     if decide (3_000_000 ≤ localTheftHugeFloorFen ∧ localTheftHugeFloorFen ≤ 10_000_000) then
       FactStatus.ofBool (decide (localTheftHugeFloorFen ≤ robberyAmountFen))
     else .undetermined⟩

/-- `法释〔2000〕35号` 第5条“持枪抢劫”的两类行为方式（使用枪支 vs. 向被害人显示持有、佩带的枪支）。 -/
@[legal_model, legal_non_action] inductive FirearmDisplayMode where
  | usedFirearm
  | displayedHeldOrWornFirearm
  deriving DecidableEq, Repr

@[legal_model] def firearmDisplayModes : LegalModel (List FirearmDisplayMode) :=
  ⟨{ source := ⟨⟨.pending "fashi_2000_35" "最高人民法院关于审理抢劫案件具体应用法律若干问题的解释",
        "2000-11-28", 5, "1"⟩,
        "刑法第二百六十三条第（七）项规定的“持枪抢劫”，是指行为人使用枪支或者向被害人显示持有、佩带的枪支进行抢劫的行为。“枪支”的概念和范围，适用《中华人民共和国枪支管理法》的规定。"⟩
     methods := [.literal]
     conclusion := "持枪抢劫要求行为人在抢劫中使用枪支或者向被害人显示其持有、佩带的枪支。"
     scopeNote := "虽随身暗藏真枪但既未使用亦未向被害人显示的，不构成持枪抢劫。" },
   [.usedFirearm, .displayedHeldOrWornFirearm]⟩

@[legal_model] def firearmDisplayModeTerms :
    LegalModel.EnumerationMapping firearmDisplayModes :=
  { entries := [
      ("使用枪支", [.usedFirearm]),
      ("向被害人显示持有、佩带的枪支", [.displayedHeldOrWornFirearm])] }

/-- `法释〔2000〕35号` 第5条“持枪抢劫”事实记录。 -/
@[legal_model] structure FirearmRobberyFacts where
  isRealFirearmUnderGunControlLaw : FactStatus
  displayMode : FirearmDisplayMode → FactStatus

/-- `法释〔2000〕35号` 第5条“持枪抢劫”认定规则：严格要求符合《枪支管理法》的真枪（排除仿真假枪/玩具枪）且实际使用或向被害人显示。 -/
@[legal_model] def qualifiesArmedWithFirearmRobbery :
    LegalModel (FirearmRobberyFacts → FactStatus) :=
  ⟨{ source := firearmDisplayModes.reading.source
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 263 "1.7" "（七）持枪抢劫的；",
        .relatedProvision, "刑法第263条第7项持枪抢劫法定加重条款。"⟩]
     methods := [.literal, .systematic]
     conclusion := "须同时满足涉案器械符合《枪支管理法》关于枪支的法定界定（排除无发射杀伤功能的假枪、仿真枪）及在抢劫中使用或向被害人显示持有、佩带的枪支。"
     scopeNote := "持假枪抢劫或者暗藏真枪既未使用亦未显示的，排除适用第263条第（七）项。"
     externalFacts := ["涉案枪支是否符合《枪支管理法》鉴定标准、抢劫时是否使用或向被害人显示。"] },
   fun g =>
     g.isRealFirearmUnderGunControlLaw.and
       ((g.displayMode .usedFirearm).or (g.displayMode .displayedHeldOrWornFirearm))⟩

/-- 第263条抢劫罪案件事实。 -/
@[legal_model] structure Art263Facts where
  means : RobberyMeans → FactStatus
  targetedPublicOrPrivateProperty : FactStatus
  aggravation : RobberyAggravation → FactStatus

/-- 汇总第263条八项法定加重情形的三值析取辅助判断（共用辅助函数，不重复注册同类型 `LegalModel`）。 -/
@[legal_model] def art263AnyAggravation (f : Art263Facts) : FactStatus :=
  anyStatus [
    f.aggravation .item1_householdRobbery,
    f.aggravation .item2_publicTransportRobbery,
    f.aggravation .item3_bankOrFinancialInstitutionRobbery,
    f.aggravation .item4_repeatedOrHugeAmountRobbery,
    f.aggravation .item5_causingSeriousInjuryOrDeath,
    f.aggravation .item6_impersonatingMilitaryOrPolice,
    f.aggravation .item7_armedWithFirearmRobbery,
    f.aggravation .item8_militaryOrDisasterReliefMaterials]

/-- 第263条抢劫罪入罪要件判定：不设基础数额门槛，凡以暴力、胁迫或者其他方法抢劫公私财物即成立抢劫罪。 -/
@[legal_model] def art263Conviction : LegalModel (Art263Facts → FactStatus) :=
  ⟨{ source := fixedTermMonthBounds.reading.source
     methods := [.literal]
     conclusion := "行为人采用暴力、胁迫或者其他方法之一抢劫公私财物的，即构成第263条抢劫罪，不以达到特定财物数额为入罪前提。"
     scopeNote := "携带凶器抢夺、驾车强行夺取及第269条事后转化型抢劫分别在对应条款拟制接入第263条。"
     externalFacts := ["强制手段类型及以非法占有为目的劫取公私财物事实。"] },
   fun f =>
     (anyStatus [f.means .violence, f.means .coercion, f.means .otherMethod]).and
       f.targetedPublicOrPrivateProperty⟩

/-- 第263条抢劫罪量刑档位选择：
基础犯处三年以上十年以下有期徒刑并处罚金；八项加重情形任一确证即升入十年以上有期徒刑、无期徒刑或者死刑，并处罚金或者没收财产；
无任一加重项确证但存在未决加重项时返回 `none`（fail-closed）。 -/
@[legal_model] def art263Sentencing : LegalModel (Art263Facts → Option SentenceBand) :=
  ⟨{ source := fixedTermMonthBounds.reading.source
     supporting := robberyAggravations.reading.supporting
     methods := [.literal, .systematic]
     conclusion := "抢劫罪成立后，八项加重情形全否定时适用36至120个月有期徒刑并处罚金；任一加重情形确证时适用120个月以上有期徒刑、无期徒刑或死刑，并处罚金或者没收财产。"
     scopeNote := "任一未决加重情形在无其他已确证加重情形时阻断降档。"
     externalFacts := ["第263条入罪事实及第（一）至（八）项加重情形核定状态。"] },
   fun f =>
     if art263Conviction.expected f = .established then
       match art263AnyAggravation f with
       | .established => some ⟨.tenYearsOrMoreLifeOrDeath, some .concurrentFineOrConfiscation⟩
       | .negated => some ⟨.threeToTenYears, some .mandatoryConcurrentFine⟩
       | .undetermined => none
     else none⟩

/-- `法释〔2001〕16号`《关于抢劫过程中故意杀人案件如何定罪问题的批复》区分的三类抢劫关联故意杀人时空与目的阶段。 -/
@[legal_model, legal_non_action] inductive RobberyHomicideScenario where
  | premeditatedKillingToSeizeProperty
  | killingDuringRobberyToOvercomeResistance
  | postRobberyKillingToSilenceWitness
  deriving DecidableEq, Repr

@[legal_model] def robberyHomicideScenarios :
    LegalModel (List RobberyHomicideScenario) :=
  ⟨{ source := ⟨⟨.pending "fashi_2001_16" "最高人民法院关于抢劫过程中故意杀人案件如何定罪问题的批复",
        "2001-05-26", .body, "1"⟩,
        "行为人为劫取财物而预谋故意杀人，或者在劫取财物过程中，为制服被害人反抗而故意杀人的，以抢劫罪定罪处罚。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2001_16" "最高人民法院关于抢劫过程中故意杀人案件如何定罪问题的批复",
          "2001-05-26", .body, "2"⟩,
        "行为人实施抢劫后，为灭口而故意杀人的，以抢劫罪和故意杀人罪定罪，实行数罪并罚。"⟩,
        .authoritativeInterpretation, "实施抢劫后为灭口而故意杀人的阶段划分。"⟩]
     methods := [.literal, .systematic]
     conclusion := "批复将抢劫关联故意杀人严格划分为事前为劫财预谋杀人、事中为制服反抗杀人与事后为灭口杀人三类情形。"
     scopeNote := "仅针对与抢劫行为前后关联的故意杀人行为定性。" },
   [.premeditatedKillingToSeizeProperty,
    .killingDuringRobberyToOvercomeResistance,
    .postRobberyKillingToSilenceWitness]⟩

@[legal_model] def robberyHomicideScenarioTerms :
    LegalModel.EnumerationMapping robberyHomicideScenarios :=
  { entries := [
      ("为劫取财物而预谋故意杀人", [.premeditatedKillingToSeizeProperty]),
      ("在劫取财物过程中，为制服被害人反抗而故意杀人", [.killingDuringRobberyToOvercomeResistance]),
      ("实施抢劫后，为灭口而故意杀人", [.postRobberyKillingToSilenceWitness])] }

/-- `法释〔2001〕16号` 规定的两类罪数处断结论（以抢劫罪一罪定罪处罚 vs. 抢劫罪与故意杀人罪数罪并罚）。 -/
@[legal_model, legal_non_action] inductive RobberyHomicideChargeOutcome where
  | singleChargeArt263Robbery
  | cumulativeChargesArt263AndArt232Murder
  deriving DecidableEq, Repr

@[legal_model] def robberyHomicideChargeOutcomes :
    LegalModel (List RobberyHomicideChargeOutcome) :=
  ⟨{ source := ⟨⟨.pending "fashi_2001_16" "最高人民法院关于抢劫过程中故意杀人案件如何定罪问题的批复",
        "2001-05-26", .body, "2"⟩,
        "行为人实施抢劫后，为灭口而故意杀人的，以抢劫罪和故意杀人罪定罪，实行数罪并罚。"⟩
     supporting := [
       ⟨robberyHomicideScenarios.reading.source, .authoritativeInterpretation,
        "事前预谋劫财杀人或事中制服反抗杀人以抢劫罪一罪定罪处罚。"⟩]
     methods := [.literal]
     conclusion := "抢劫关联故意杀人依阶段与主观目的分流为抢劫罪单一定罪与抢劫罪、故意杀人罪数罪并罚两种罪数结论。"
     scopeNote := "数罪并罚具体刑期合并适用刑法第69条。" },
   [.singleChargeArt263Robbery, .cumulativeChargesArt263AndArt232Murder]⟩

@[legal_model] def robberyHomicideChargeOutcomeTerms :
    LegalModel.EnumerationMapping robberyHomicideChargeOutcomes :=
  { entries := [
      ("以抢劫罪定罪处罚", [.singleChargeArt263Robbery]),
      ("以抢劫罪和故意杀人罪定罪，实行数罪并罚", [.cumulativeChargesArt263AndArt232Murder])] }

/-- 抢劫关联故意杀人定性输入事实。 -/
@[legal_model] structure RobberyHomicideFacts where
  robberyConductOrIntent : FactStatus
  intentionalKilling : FactStatus
  scenario : Option RobberyHomicideScenario

/-- `法释〔2001〕16号` 抢劫关联故意杀人定罪与并罚分流规则。 -/
@[legal_model] def classifyRobberyRelatedHomicide :
    LegalModel (RobberyHomicideFacts → Option RobberyHomicideChargeOutcome) :=
  ⟨{ source := robberyHomicideScenarios.reading.source
     supporting := [
       ⟨robberyHomicideChargeOutcomes.reading.source, .authoritativeInterpretation,
        "抢劫后为灭口而故意杀人实行数罪并罚。"⟩,
       ⟨fixedTermMonthBounds.reading.source, .relatedProvision, "刑法第263条抢劫罪规定。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 263 "1.5" "（五）抢劫致人重伤、死亡的；",
        .relatedProvision, "抢劫致人重伤、死亡纳入第263条加重法定刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 232 "1"
        "故意杀人的，处死刑、无期徒刑或者十年以上有期徒刑；情节较轻的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "刑法第232条故意杀人罪规定。"⟩]
     methods := [.literal, .systematic]
     conclusion := "为劫取财物预谋故意杀人或在劫取财物过程中为制服反抗故意杀人的，杀人行为被抢劫罪吸收，仅以第263条抢劫罪一罪定罪处罚；实施抢劫后另起犯意为灭口而故意杀人的，同时构成第263条抢劫罪与第232条故意杀人罪，实行数罪并罚。"
     scopeNote := "抢劫事实、故意杀人事实未确证或阶段未查明时返回 `none`。"
     externalFacts := ["劫取财物事实或预谋、故意杀人行为、杀人发生于劫财前中抑或实施抢劫后为灭口。"] },
   fun f =>
     if f.robberyConductOrIntent = .established ∧ f.intentionalKilling = .established then
       match f.scenario with
       | some .premeditatedKillingToSeizeProperty => some .singleChargeArt263Robbery
       | some .killingDuringRobberyToOvercomeResistance => some .singleChargeArt263Robbery
       | some .postRobberyKillingToSilenceWitness => some .cumulativeChargesArt263AndArt232Murder
       | none => none
     else none⟩

/-- 第232条故意杀人罪独立量刑档位输入事实（供抢劫后灭口数罪并罚中故意杀人罪一罪量刑核对）。 -/
@[legal_model] structure Art232Facts where
  intentionalHomicide : FactStatus
  minorCircumstances : FactStatus

/-- 第232条故意杀人罪法定刑档位选择：基本档为死刑、无期徒刑或者十年以上有期徒刑（无附加财产刑），情节较轻档为三年以上十年以下有期徒刑。 -/
@[legal_model] def art232Sentencing : LegalModel (Art232Facts → Option SentenceBand) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 232 "1"
        "故意杀人的，处死刑、无期徒刑或者十年以上有期徒刑；情节较轻的，处三年以上十年以下有期徒刑。"
     methods := [.literal]
     conclusion := "故意杀人罪成立后，非情节较轻者适用十年以上有期徒刑、无期徒刑或者死刑（分则本条不设罚金或没收财产），情节较轻者适用三年以上十年以下有期徒刑。"
     scopeNote := "仅表征第232条单罪法定刑幅度；与第263条并罚时须合并第263条必并财产刑。"
     externalFacts := ["故意杀人构成事实及是否属于情节较轻。"] },
   fun f =>
     if f.intentionalHomicide = .established then
       match f.minorCircumstances with
       | .negated => some ⟨.tenYearsOrMoreLifeOrDeath, none⟩
       | .established => some ⟨.threeToTenYears, none⟩
       | .undetermined => none
     else none⟩

theorem art263Conviction_iff (f : Art263Facts) :
    (art263Conviction.expected f = .established ↔
      (f.means .violence = .established ∨
       f.means .coercion = .established ∨
       f.means .otherMethod = .established) ∧
      f.targetedPublicOrPrivateProperty = .established) ∧
    art263Conviction.expected { f with means := fun _ => .negated } = .negated ∧
    art263Conviction.expected { f with targetedPublicOrPrivateProperty := .negated } = .negated ∧
    art263Conviction.expected {
      f with
      means := fun | .violence => .undetermined | _ => .negated
      targetedPublicOrPrivateProperty := .established
    } = .undetermined := by
  refine ⟨?_, ?_, ?_, rfl⟩
  · simp only [art263Conviction, FactStatus.and_eq_established_iff, anyStatus,
      or_established_iff, reduceCtorEq, or_false]
  · simp [art263Conviction, anyStatus, FactStatus.or, FactStatus.and]
  · cases hm : anyStatus [f.means .violence, f.means .coercion, f.means .otherMethod] <;>
      simp [art263Conviction, hm, FactStatus.and]

theorem art263Sentencing_basic_iff (f : Art263Facts) :
    art263Sentencing.expected f = some ⟨.threeToTenYears, some .mandatoryConcurrentFine⟩ ↔
      art263Conviction.expected f = .established ∧
      ∀ a : RobberyAggravation, f.aggravation a = .negated := by
  by_cases hConv : art263Conviction.expected f = .established
  · constructor
    · intro hSent
      refine ⟨hConv, ?_⟩
      cases hAgg : art263AnyAggravation f with
      | established => simp [art263Sentencing, hConv, hAgg] at hSent
      | undetermined => simp [art263Sentencing, hConv, hAgg] at hSent
      | negated =>
        have hAll := (anyStatus_eq_negated_iff _).mp hAgg
        intro a
        cases a <;> exact hAll _ (by simp)
    · rintro ⟨_, hNone⟩
      have hAgg : art263AnyAggravation f = .negated := by
        apply (anyStatus_eq_negated_iff _).mpr
        intro x hx
        simp only [List.mem_cons, List.not_mem_nil, or_false] at hx
        rcases hx with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> exact hNone _
      simp [art263Sentencing, hConv, hAgg]
  · simp [art263Sentencing, hConv]

theorem art263Sentencing_aggravated_iff (f : Art263Facts) :
    (art263Sentencing.expected f =
      some ⟨.tenYearsOrMoreLifeOrDeath, some .concurrentFineOrConfiscation⟩ ↔
      art263Conviction.expected f = .established ∧
      ∃ a : RobberyAggravation, f.aggravation a = .established) ∧
    art263Sentencing.expected {
      means := fun | .violence => .established | _ => .negated
      targetedPublicOrPrivateProperty := .established
      aggravation := fun | .item1_householdRobbery => .undetermined | _ => .negated
    } = none := by
  refine ⟨?_, rfl⟩
  by_cases hConv : art263Conviction.expected f = .established
  · constructor
    · intro hSent
      refine ⟨hConv, ?_⟩
      cases hAgg : art263AnyAggravation f with
      | negated => simp [art263Sentencing, hConv, hAgg] at hSent
      | undetermined => simp [art263Sentencing, hConv, hAgg] at hSent
      | established =>
        rcases (anyStatus_eq_established_iff _).mp hAgg with ⟨x, hx, hxEst⟩
        simp only [List.mem_cons, List.not_mem_nil, or_false] at hx
        rcases hx with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
        · exact ⟨.item1_householdRobbery, hxEst⟩
        · exact ⟨.item2_publicTransportRobbery, hxEst⟩
        · exact ⟨.item3_bankOrFinancialInstitutionRobbery, hxEst⟩
        · exact ⟨.item4_repeatedOrHugeAmountRobbery, hxEst⟩
        · exact ⟨.item5_causingSeriousInjuryOrDeath, hxEst⟩
        · exact ⟨.item6_impersonatingMilitaryOrPolice, hxEst⟩
        · exact ⟨.item7_armedWithFirearmRobbery, hxEst⟩
        · exact ⟨.item8_militaryOrDisasterReliefMaterials, hxEst⟩
    · rintro ⟨_, a, ha⟩
      have hAgg : art263AnyAggravation f = .established := by
        apply (anyStatus_eq_established_iff _).mpr
        cases a <;> exact ⟨_, by simp, ha⟩
      simp [art263Sentencing, hConv, hAgg]
  · simp [art263Sentencing, hConv]

theorem householdRobbery_qualification_and_shopDwelling_exclusion (h : HouseholdRobberyFacts) :
    (qualifiesHouseholdRobbery.expected h = .established ↔
      h.familyLivingResidence = .established ∧
      h.relativelyIsolatedFromOutside = .established ∧
      (h.enteredWithRobberyIntent = .established ∨
       h.enteredForTheftAndUsedForceOnTheSpotWhenDiscovered = .established) ∧
      h.robberyOrConvertedForceInside = .established) ∧
    -- 营业时间内进入未与外界相对隔离的商住两用门店抢劫，排除入户抢劫加重
    qualifiesHouseholdRobbery.expected {
      h with
      familyLivingResidence := .established
      relativelyIsolatedFromOutside := .negated
      enteredWithRobberyIntent := .established
      robberyOrConvertedForceInside := .established
    } = .negated ∧
    -- 合法或非犯罪目的入户后临时起意抢劫，且非入户盗窃当场转化，排除入户抢劫加重
    qualifiesHouseholdRobbery.expected {
      h with
      familyLivingResidence := .established
      relativelyIsolatedFromOutside := .established
      enteredWithRobberyIntent := .negated
      enteredForTheftAndUsedForceOnTheSpotWhenDiscovered := .negated
      robberyOrConvertedForceInside := .established
    } = .negated ∧
    -- 入户盗窃因被发现而当场使用暴力或以暴力相威胁（法释〔2000〕35号第1条第2款），成立入户抢劫
    qualifiesHouseholdRobbery.expected {
      familyLivingResidence := .established
      relativelyIsolatedFromOutside := .established
      enteredWithRobberyIntent := .negated
      enteredForTheftAndUsedForceOnTheSpotWhenDiscovered := .established
      robberyOrConvertedForceInside := .established
    } = .established := by
  refine ⟨?_, rfl, rfl, rfl⟩
  simp [qualifiesHouseholdRobbery, FactStatus.all, FactStatus.and_eq_established_iff,
    or_established_iff]

theorem publicTransportRobbery_iff_and_smallTaxi_exclusion (p : PublicTransportRobberyFacts) :
    (qualifiesPublicTransportRobbery.expected p = .established ↔
      ((∃ v : PublicTransportVehicle, p.enumeratedVehicle v = .established) ∨
       p.otherOperatingMotorPublicTransport = .established) ∧
      p.inOperationForPassengerTransport = .established ∧
      (p.mode .onBoardAgainstPassengersOrCrew = .established ∨
       p.mode .interceptEnRouteAgainstOccupants = .established)) ∧
    -- 小型出租车（既非大中型出租车等五类明列公共交通工具，亦非其他机动公共客运工具）排除本项加重
    qualifiesPublicTransportRobbery.expected {
      enumeratedVehicle := fun _ => .negated
      otherOperatingMotorPublicTransport := .negated
      inOperationForPassengerTransport := .established
      mode := fun | .onBoardAgainstPassengersOrCrew => .established | _ => .negated
    } = .negated ∧
    -- 大、中型出租车运营途中载客被抢，以及拦截运行途中的公共汽车抢劫车上人员，均成立本项加重
    qualifiesPublicTransportRobbery.expected {
      enumeratedVehicle := fun | .largeOrMediumTaxi => .established | _ => .negated
      otherOperatingMotorPublicTransport := .negated
      inOperationForPassengerTransport := .established
      mode := fun | .onBoardAgainstPassengersOrCrew => .established | _ => .negated
    } = .established ∧
    qualifiesPublicTransportRobbery.expected {
      enumeratedVehicle := fun | .publicBus => .established | _ => .negated
      otherOperatingMotorPublicTransport := .negated
      inOperationForPassengerTransport := .established
      mode := fun | .interceptEnRouteAgainstOccupants => .established | _ => .negated
    } = .established := by
  refine ⟨?_, rfl, rfl, rfl⟩
  simp only [qualifiesPublicTransportRobbery, FactStatus.all, FactStatus.and_eq_established_iff,
    anyStatus, or_established_iff, reduceCtorEq, or_false, and_true]
  constructor
  · rintro ⟨hV, hOp, hMode⟩
    refine ⟨?_, hOp, hMode⟩
    rcases hV with h1 | h2 | h3 | h4 | h5 | hOth
    · exact Or.inl ⟨.publicBus, h1⟩
    · exact Or.inl ⟨.largeOrMediumTaxi, h2⟩
    · exact Or.inl ⟨.train, h3⟩
    · exact Or.inl ⟨.ship, h4⟩
    · exact Or.inl ⟨.aircraft, h5⟩
    · exact Or.inr hOth
  · rintro ⟨hV, hOp, hMode⟩
    refine ⟨?_, hOp, hMode⟩
    rcases hV with ⟨v, hv⟩ | hOth
    · cases v <;> simp [hv]
    · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr hOth))))

theorem financialRobbery_iff_and_armoredVehicle_boundary (b : FinancialRobberyFacts) :
    (qualifiesFinancialInstitutionRobbery.expected b = .established ↔
      b.targetsInstitutionOperatingFundsSecuritiesOrClientFunds = .established ∨
      (b.targetsArmoredCashVehicle = .established ∧ b.armoredVehicleInUse = .established)) ∧
    -- 正在使用中的运钞车视为抢劫银行或者其他金融机构
    qualifiesFinancialInstitutionRobbery.expected {
      targetsInstitutionOperatingFundsSecuritiesOrClientFunds := .negated
      targetsArmoredCashVehicle := .established
      armoredVehicleInUse := .established
    } = .established ∧
    -- 非正在使用中的空置/维修运钞车且未针对机构经营资金或客户资金，不成立本项加重
    qualifiesFinancialInstitutionRobbery.expected {
      targetsInstitutionOperatingFundsSecuritiesOrClientFunds := .negated
      targetsArmoredCashVehicle := .established
      armoredVehicleInUse := .negated
    } = .negated := by
  refine ⟨?_, rfl, rfl⟩
  simp [qualifiesFinancialInstitutionRobbery, or_established_iff,
    FactStatus.and_eq_established_iff]

theorem hugeRobberyAmount_iff_and_boundaries (localFloorFen amountFen : Nat) :
    (qualifiesHugeRobberyAmount.expected localFloorFen amountFen = .established ↔
      3_000_000 ≤ localFloorFen ∧ localFloorFen ≤ 10_000_000 ∧ localFloorFen ≤ amountFen) ∧
    qualifiesHugeRobberyAmount.expected 2_999_999 5_000_000 = .undetermined ∧
    qualifiesHugeRobberyAmount.expected 10_000_001 12_000_000 = .undetermined ∧
    qualifiesHugeRobberyAmount.expected 3_000_000 2_999_999 = .negated ∧
    qualifiesHugeRobberyAmount.expected 3_000_000 3_000_000 = .established ∧
    qualifiesHugeRobberyAmount.expected 10_000_000 9_999_999 = .negated ∧
    qualifiesHugeRobberyAmount.expected 10_000_000 10_000_000 = .established := by
  refine ⟨?_, rfl, rfl, rfl, rfl, rfl, rfl⟩
  dsimp only [qualifiesHugeRobberyAmount]
  by_cases hBand : 3_000_000 ≤ localFloorFen ∧ localFloorFen ≤ 10_000_000
  · simp only [decide_eq_true hBand, ↓reduceIte]
    by_cases hAmt : localFloorFen ≤ amountFen
    · simp [FactStatus.ofBool, hBand, hAmt]
    · simp [FactStatus.ofBool, hAmt]
  · simp only [decide_eq_false hBand, Bool.false_eq_true, ↓reduceIte, reduceCtorEq, false_iff]
    intro h
    exact hBand ⟨h.1, h.2.1⟩

theorem firearmRobbery_iff_and_fakeOrConcealedGun_exclusion (g : FirearmRobberyFacts) :
    (qualifiesArmedWithFirearmRobbery.expected g = .established ↔
      g.isRealFirearmUnderGunControlLaw = .established ∧
      (g.displayMode .usedFirearm = .established ∨
       g.displayMode .displayedHeldOrWornFirearm = .established)) ∧
    -- 持仿真假枪、玩具枪向被害人显示抢劫，不成立第263条第（七）项持枪抢劫
    qualifiesArmedWithFirearmRobbery.expected {
      isRealFirearmUnderGunControlLaw := .negated
      displayMode := fun _ => .established
    } = .negated ∧
    -- 随身暗藏真枪但抢劫全程既未使用亦未向被害人显示，不成立持枪抢劫
    qualifiesArmedWithFirearmRobbery.expected {
      isRealFirearmUnderGunControlLaw := .established
      displayMode := fun _ => .negated
    } = .negated ∧
    -- 持符合《枪支管理法》的真枪向被害人显示佩带枪支，成立持枪抢劫
    qualifiesArmedWithFirearmRobbery.expected {
      isRealFirearmUnderGunControlLaw := .established
      displayMode := fun | .displayedHeldOrWornFirearm => .established | _ => .negated
    } = .established := by
  refine ⟨?_, rfl, rfl, rfl⟩
  simp [qualifiesArmedWithFirearmRobbery, FactStatus.and_eq_established_iff, or_established_iff]

theorem robberyHomicide_single_vs_cumulative_bifurcation
    (f : RobberyHomicideFacts) (m : Art232Facts) :
    (classifyRobberyRelatedHomicide.expected f = some .singleChargeArt263Robbery ↔
      f.robberyConductOrIntent = .established ∧
      f.intentionalKilling = .established ∧
      (f.scenario = some .premeditatedKillingToSeizeProperty ∨
       f.scenario = some .killingDuringRobberyToOvercomeResistance)) ∧
    (classifyRobberyRelatedHomicide.expected f =
      some .cumulativeChargesArt263AndArt232Murder ↔
      f.robberyConductOrIntent = .established ∧
      f.intentionalKilling = .established ∧
      f.scenario = some .postRobberyKillingToSilenceWitness) ∧
    (art232Sentencing.expected m = some ⟨.tenYearsOrMoreLifeOrDeath, none⟩ ↔
      m.intentionalHomicide = .established ∧ m.minorCircumstances = .negated) ∧
    (art232Sentencing.expected m = some ⟨.threeToTenYears, none⟩ ↔
      m.intentionalHomicide = .established ∧ m.minorCircumstances = .established) ∧
    classifyRobberyRelatedHomicide.expected { f with scenario := none } = none ∧
    art232Sentencing.expected {
      intentionalHomicide := .established
      minorCircumstances := .undetermined
    } = none := by
  refine ⟨?_, ?_, ?_, ?_, ?_, rfl⟩
  · cases hR : f.robberyConductOrIntent <;>
      cases hK : f.intentionalKilling <;>
      cases hS : f.scenario with
      | none => simp [classifyRobberyRelatedHomicide, hR, hK, hS]
      | some sc => cases sc <;> simp [classifyRobberyRelatedHomicide, hR, hK, hS]
  · cases hR : f.robberyConductOrIntent <;>
      cases hK : f.intentionalKilling <;>
      cases hS : f.scenario with
      | none => simp [classifyRobberyRelatedHomicide, hR, hK, hS]
      | some sc => cases sc <;> simp [classifyRobberyRelatedHomicide, hR, hK, hS]
  · cases hH : m.intentionalHomicide <;>
      cases hM : m.minorCircumstances <;>
      simp [art232Sentencing, hH, hM]
  · cases hH : m.intentionalHomicide <;>
      cases hM : m.minorCircumstances <;>
      simp [art232Sentencing, hH, hM]
  · simp [classifyRobberyRelatedHomicide]

/-! ## 三、第267条抢夺罪、`法释〔2013〕25号` 省际数额幅度、50%折半入罪/升档与凶器及车辆转化抢劫 -/

/-- `法释〔2013〕25号` 第1条授权各省、自治区、直辖市在法定幅度内确定的三档抢夺罪具体数额标准（单位：分，`1` 元 = `100` 分）：
- 数额较大：一千元至三千元以上（`100_000..300_000` 分）；
- 数额巨大：三万元至八万元以上（`3_000_000..8_000_000` 分）；
- 数额特别巨大：二十万元至四十万元以上（`20_000_000..40_000_000` 分）。 -/
@[legal_model] structure SnatchingRegionalThresholds where
  largerFloorFen : Nat
  hugeFloorFen : Nat
  especiallyHugeFloorFen : Nat
  deriving DecidableEq, Repr

/-- `法释〔2013〕25号` 第1条第1款与第2款省际抢夺数额标准合法幅度校验。 -/
@[legal_model] def validSnatchingThresholds :
    LegalModel (SnatchingRegionalThresholds → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
        "2013-11-18", 1, "1"⟩,
        "抢夺公私财物价值一千元至三千元以上、三万元至八万元以上、二十万元至四十万元以上的，应当分别认定为刑法第二百六十七条规定的“数额较大”“数额巨大”“数额特别巨大”。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
          "2013-11-18", 1, "2"⟩,
        "各省、自治区、直辖市高级人民法院、人民检察院可以根据本地区经济发展状况，并考虑社会治安状况，在前款规定的数额幅度内，确定本地区执行的具体数额标准，报最高人民法院、最高人民检察院批准。"⟩,
        .authoritativeInterpretation, "省级两院在前款幅度内确定具体执行标准并报两高批准。"⟩,
       ⟨propertyCustodialTiers.reading.source, .relatedProvision, "刑法第267条第1款抢夺罪三档数额门槛。"⟩]
     methods := [.literal]
     conclusion := "省际具体标准须同时落入100_000至300_000分（较大）、3_000_000至8_000_000分（巨大）与20_000_000至40_000_000分（特别巨大）三段闭区间。"
     scopeNote := "超出法定授权幅度的配置视为无效参数，下游量刑路由拒绝作出定档结论。" },
   fun t =>
     decide (100_000 ≤ t.largerFloorFen ∧ t.largerFloorFen ≤ 300_000 ∧
             3_000_000 ≤ t.hugeFloorFen ∧ t.hugeFloorFen ≤ 8_000_000 ∧
             20_000_000 ≤ t.especiallyHugeFloorFen ∧ t.especiallyHugeFloorFen ≤ 40_000_000)⟩

/-- `法释〔2013〕25号` 第2条第（一）至（十）项触发“数额较大”标准按百分之五十确定的十类法定从严情形。 -/
@[legal_model, legal_non_action] inductive SnatchingHalfEntryPlot where
  | item1_priorRobberySnatchingOrLootingCriminalPenalty
  | item2_priorSnatchingOrLootingAdminPenaltyWithinOneYear
  | item3_threeOrMoreSnatchingsWithinOneYear
  | item4_drivingMotorOrNonMotorVehicle
  | item5_organizingOrControllingMinors
  | item6_targetingVulnerableVictims
  | item7_snatchingPatientsOrRelativesInHospital
  | item8_snatchingDisasterReliefOrSupportFunds
  | item9_duringEmergenciesAtIncidentSite
  | item10_causingMinorInjuryOrMentalDisorder
  deriving DecidableEq, Repr

@[legal_model] def snatchingHalfEntryPlots :
    LegalModel (List SnatchingHalfEntryPlot) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
        "2013-11-18", 2, "1"⟩,
        "抢夺公私财物，具有下列情形之一的，“数额较大”的标准按照前条规定标准的百分之五十确定："⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
          "2013-11-18", 2, "1.1"⟩, "（一）曾因抢劫、抢夺或者聚众哄抢受过刑事处罚的；"⟩,
        .authoritativeInterpretation, "第2条第1项刑事处罚前科。"⟩,
       ⟨⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
          "2013-11-18", 2, "1.2"⟩, "（二）一年内曾因抢夺或者哄抢受过行政处罚的；"⟩,
        .authoritativeInterpretation, "第2条第2项一年内行政处罚劣迹。"⟩,
       ⟨⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
          "2013-11-18", 2, "1.3"⟩, "（三）一年内抢夺三次以上的；"⟩,
        .authoritativeInterpretation, "第2条第3项一年内抢夺三次以上。"⟩,
       ⟨⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
          "2013-11-18", 2, "1.4"⟩, "（四）驾驶机动车、非机动车抢夺的；"⟩,
        .authoritativeInterpretation, "第2条第4项驾驶机动车、非机动车抢夺。"⟩,
       ⟨⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
          "2013-11-18", 2, "1.5"⟩, "（五）组织、控制未成年人抢夺的；"⟩,
        .authoritativeInterpretation, "第2条第5项组织、控制未成年人抢夺。"⟩,
       ⟨⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
          "2013-11-18", 2, "1.6"⟩, "（六）抢夺老年人、未成年人、孕妇、携带婴幼儿的人、残疾人、丧失劳动能力人的财物的；"⟩,
        .authoritativeInterpretation, "第2条第6项抢夺特定弱势群体财物。"⟩,
       ⟨⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
          "2013-11-18", 2, "1.7"⟩, "（七）在医院抢夺病人或者其亲友财物的；"⟩,
        .authoritativeInterpretation, "第2条第7项在医院抢夺病人或其亲友财物。"⟩,
       ⟨⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
          "2013-11-18", 2, "1.8"⟩, "（八）抢夺救灾、抢险、防汛、优抚、扶贫、移民、救济款物的；"⟩,
        .authoritativeInterpretation, "第2条第8项抢夺救灾抢险等特定款物。"⟩,
       ⟨⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
          "2013-11-18", 2, "1.9"⟩, "（九）自然灾害、事故灾害、社会安全事件等突发事件期间，在事件发生地抢夺的；"⟩,
        .authoritativeInterpretation, "第2条第9项突发事件期间在事件发生地抢夺。"⟩,
       ⟨⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
          "2013-11-18", 2, "1.10"⟩, "（十）导致他人轻伤或者精神失常等严重后果的。"⟩,
        .authoritativeInterpretation, "第2条第10项导致他人轻伤或精神失常等严重后果。"⟩]
     methods := [.literal, .systematic]
     conclusion := "全部十项情形均可将第267条第1款“数额较大”入罪门槛折半至50%；但依本解释第3条第（三）项与第4条第（二）项，仅第（三）至（十）项可进一步用于“数额巨大”“数额特别巨大”的50%折半升档。"
     scopeNote := "第（一）（二）项前科与行政处罚记录仅作用于入罪门槛折半，不触发第二档、第三档50%折半升档。" },
   [.item1_priorRobberySnatchingOrLootingCriminalPenalty,
    .item2_priorSnatchingOrLootingAdminPenaltyWithinOneYear,
    .item3_threeOrMoreSnatchingsWithinOneYear,
    .item4_drivingMotorOrNonMotorVehicle,
    .item5_organizingOrControllingMinors,
    .item6_targetingVulnerableVictims,
    .item7_snatchingPatientsOrRelativesInHospital,
    .item8_snatchingDisasterReliefOrSupportFunds,
    .item9_duringEmergenciesAtIncidentSite,
    .item10_causingMinorInjuryOrMentalDisorder]⟩

@[legal_model] def snatchingHalfEntryPlotTerms :
    LegalModel.EnumerationMapping snatchingHalfEntryPlots :=
  { entries := [
      ("曾因抢劫、抢夺或者聚众哄抢受过刑事处罚", [.item1_priorRobberySnatchingOrLootingCriminalPenalty]),
      ("一年内曾因抢夺或者哄抢受过行政处罚", [.item2_priorSnatchingOrLootingAdminPenaltyWithinOneYear]),
      ("一年内抢夺三次以上", [.item3_threeOrMoreSnatchingsWithinOneYear]),
      ("驾驶机动车、非机动车抢夺", [.item4_drivingMotorOrNonMotorVehicle]),
      ("组织、控制未成年人抢夺", [.item5_organizingOrControllingMinors]),
      ("抢夺老年人、未成年人、孕妇、携带婴幼儿的人、残疾人、丧失劳动能力人的财物", [.item6_targetingVulnerableVictims]),
      ("在医院抢夺病人或者其亲友财物", [.item7_snatchingPatientsOrRelativesInHospital]),
      ("抢夺救灾、抢险、防汛、优抚、扶贫、移民、救济款物", [.item8_snatchingDisasterReliefOrSupportFunds]),
      ("自然灾害、事故灾害、社会安全事件等突发事件期间，在事件发生地抢夺", [.item9_duringEmergenciesAtIncidentSite]),
      ("导致他人轻伤或者精神失常等严重后果", [.item10_causingMinorInjuryOrMentalDisorder])] }

/-- `法释〔2013〕25号` 第2条第（三）至（十）项子集三值汇总（供第3条第3项、第4条第2项50%折半升档复用）。 -/
@[legal_model] def anySnatchingPlotItems3To10 (plot : SnatchingHalfEntryPlot → FactStatus) :
    FactStatus :=
  anyStatus [
    plot .item3_threeOrMoreSnatchingsWithinOneYear,
    plot .item4_drivingMotorOrNonMotorVehicle,
    plot .item5_organizingOrControllingMinors,
    plot .item6_targetingVulnerableVictims,
    plot .item7_snatchingPatientsOrRelativesInHospital,
    plot .item8_snatchingDisasterReliefOrSupportFunds,
    plot .item9_duringEmergenciesAtIncidentSite,
    plot .item10_causingMinorInjuryOrMentalDisorder]

/-- `法释〔2013〕25号` 第2条第（一）至（十）项全集三值汇总（供50%折半入罪判断）。 -/
@[legal_model] def anySnatchingPlotItems1To10 (plot : SnatchingHalfEntryPlot → FactStatus) :
    FactStatus :=
  (plot .item1_priorRobberySnatchingOrLootingCriminalPenalty).or
    ((plot .item2_priorSnatchingOrLootingAdminPenaltyWithinOneYear).or
      (anySnatchingPlotItems3To10 plot))

/-- `法释〔2000〕35号` 第6条对刑法第267条第2款“携带凶器抢夺”界定的二元路径：
（1）随身携带国家禁止个人携带的器械进行抢夺（客观随身携带即足）；
（2）为了实施犯罪而携带其他器械进行抢夺（须核实为实施犯罪而携带的主观目的）。 -/
@[legal_model, legal_non_action] inductive ArmedSnatchingProng where
  | prohibitedWeaponOnPerson
  | otherInstrumentCarriedForCrime
  deriving DecidableEq, Repr

@[legal_model] def armedSnatchingProngs : LegalModel (List ArmedSnatchingProng) :=
  ⟨{ source := ⟨⟨.pending "fashi_2000_35" "最高人民法院关于审理抢劫案件具体应用法律若干问题的解释",
        "2000-11-28", 6, "1"⟩,
        "刑法第二百六十七条第二款规定的“携带凶器抢夺”，是指行为人随身携带枪支、爆炸物、管制刀具等国家禁止个人携带的器械进行抢夺或者为了实施犯罪而携带其他器械进行抢夺的行为。"⟩
     methods := [.literal]
     conclusion := "携带凶器抢夺分为随身携带国家禁止个人携带的器械抢夺与为了实施犯罪而携带其他器械抢夺两条独立判定标准。"
     scopeNote := "日常生活偶携菜刀等非国家禁止器械且非为实施犯罪而携带、抢夺中亦未使用或显示的，不属携带凶器抢夺。" },
   [.prohibitedWeaponOnPerson, .otherInstrumentCarriedForCrime]⟩

@[legal_model] def armedSnatchingProngTerms :
    LegalModel.EnumerationMapping armedSnatchingProngs :=
  { entries := [
      ("随身携带枪支、爆炸物、管制刀具等国家禁止个人携带的器械进行抢夺", [.prohibitedWeaponOnPerson]),
      ("为了实施犯罪而携带其他器械进行抢夺", [.otherInstrumentCarriedForCrime])] }

/-- 第267条第2款及 `法释〔2000〕35号` 第6条“携带凶器抢夺”转化事实记录。 -/
@[legal_model] structure ArmedSnatchingFacts where
  snatchingConduct : FactStatus
  carriedOnPersonStateProhibitedWeapon : FactStatus
  carriedOtherDangerousInstrument : FactStatus
  carriedForPurposeOfCrime : FactStatus

/-- 第267条第2款“携带凶器抢夺”转化为第263条抢劫罪判定规则。 -/
@[legal_model] def qualifiesArmedSnatchingConversion :
    LegalModel (ArmedSnatchingFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 267 "2"
        "携带凶器抢夺的，依照本法第二百六十三条的规定定罪处罚。"
     supporting := [
       ⟨armedSnatchingProngs.reading.source, .authoritativeInterpretation,
        "携带凶器抢夺的二元界定标准。"⟩,
       ⟨fixedTermMonthBounds.reading.source, .relatedProvision, "转依刑法第263条抢劫罪定罪处罚。"⟩]
     methods := [.literal, .systematic]
     conclusion := "实施抢夺行为时，凡随身携带枪支、爆炸物、管制刀具等国家禁止个人携带器械（不问携带目的），或为实施犯罪而携带其他器械的，均依第267条第2款转化为第263条抢劫罪，不受抢夺数额较大门槛限制。"
     scopeNote := "若当场实际使用或向被害人显示凶器强取财物，直接构成第263条典型抢劫罪。"
     externalFacts := ["抢夺行为、随身器械是否属国家禁止个人携带器械、其他器械是否系为实施犯罪而携带。"] },
   fun a =>
     a.snatchingConduct.and
       (a.carriedOnPersonStateProhibitedWeapon.or
         (a.carriedOtherDangerousInstrument.and a.carriedForPurposeOfCrime))⟩

/-- `法释〔2013〕25号` 第6条驾驶机动车、非机动车夺取他人财物应以抢劫罪定罪处罚的三类情形。 -/
@[legal_model, legal_non_action] inductive VehicleSnatchRobberyTrigger where
  | item1_forcibleSeizureWhenVictimHoldsOn
  | item2_crowdingRammingOrForcingDown
  | item3_knowinglyRecklessForcibleSeizureCausingMinorInjuryOrWorse
  deriving DecidableEq, Repr

@[legal_model] def vehicleSnatchRobberyTriggers :
    LegalModel (List VehicleSnatchRobberyTrigger) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
        "2013-11-18", 6, "1"⟩,
        "驾驶机动车、非机动车夺取他人财物，具有下列情形之一的，应当以抢劫罪定罪处罚："⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
          "2013-11-18", 6, "1.1"⟩, "（一）夺取他人财物时因被害人不放手而强行夺取的；"⟩,
        .authoritativeInterpretation, "第6条第1项被害人不放手仍驾车强行夺取（拖拽）。"⟩,
       ⟨⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
          "2013-11-18", 6, "1.2"⟩, "（二）驾驶车辆逼挤、撞击或者强行逼倒他人夺取财物的；"⟩,
        .authoritativeInterpretation, "第6条第2项驾驶车辆逼挤、撞击或者强行逼倒他人夺取财物。"⟩,
       ⟨⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
          "2013-11-18", 6, "1.3"⟩, "（三）明知会致人伤亡仍然强行夺取并放任造成财物持有人轻伤以上后果的。"⟩,
        .authoritativeInterpretation, "第6条第3项明知会致人伤亡仍强行夺取并放任造成轻伤以上后果。"⟩]
     methods := [.literal]
     conclusion := "驾驶机动车或非机动车夺取财物具备被害人不放手仍强行拖拽夺取、逼挤撞击或逼倒他人、或明知致人伤亡仍强行夺取并放任致轻伤以上三项之一的，直接以第263条抢劫罪定罪处罚。"
     scopeNote := "单纯驾驶机动车、非机动车趁人不备夺取且无上述强行暴力/拖拽危险行为的，仍按抢夺罪依第2条第（四）项适用50%折半标准。" },
   [.item1_forcibleSeizureWhenVictimHoldsOn,
    .item2_crowdingRammingOrForcingDown,
    .item3_knowinglyRecklessForcibleSeizureCausingMinorInjuryOrWorse]⟩

@[legal_model] def vehicleSnatchRobberyTriggerTerms :
    LegalModel.EnumerationMapping vehicleSnatchRobberyTriggers :=
  { entries := [
      ("夺取他人财物时因被害人不放手而强行夺取", [.item1_forcibleSeizureWhenVictimHoldsOn]),
      ("驾驶车辆逼挤、撞击或者强行逼倒他人夺取财物", [.item2_crowdingRammingOrForcingDown]),
      ("明知会致人伤亡仍然强行夺取并放任造成财物持有人轻伤以上后果",
       [.item3_knowinglyRecklessForcibleSeizureCausingMinorInjuryOrWorse])] }

/-- `法释〔2013〕25号` 第6条车辆飞车抢夺转定抢劫罪输入事实。 -/
@[legal_model] structure VehicleSnatchFacts where
  drivingVehicleToSeizeProperty : FactStatus
  trigger : VehicleSnatchRobberyTrigger → FactStatus

/-- `法释〔2013〕25号` 第6条驾驶车辆夺取财物转以抢劫罪定罪处罚判定规则。 -/
@[legal_model] def qualifiesVehicleRobberyConversion :
    LegalModel (VehicleSnatchFacts → FactStatus) :=
  ⟨{ source := vehicleSnatchRobberyTriggers.reading.source
     supporting :=
       vehicleSnatchRobberyTriggers.reading.supporting ++
       [⟨fixedTermMonthBounds.reading.source, .relatedProvision, "以刑法第263条抢劫罪定罪处罚。"⟩,
        ⟨propertyCustodialTiers.reading.source, .relatedProvision, "与第267条第1款普通飞车抢夺相区分。"⟩]
     methods := [.literal, .systematic]
     conclusion := "驾驶机动车或非机动车夺取他人财物并具备第6条三项压制反抗或高度人身危险情形之一的，以抢劫罪定罪处罚。"
     scopeNote := "未驾驶车辆或三项强行情形均不成立的，返回 `.negated`。"
     externalFacts := ["是否驾驶机动车或非机动车夺取财物，以及拖拽强夺、逼挤撞击逼倒或放任致轻伤以上事实。"] },
   fun v =>
     v.drivingVehicleToSeizeProperty.and
       (anyStatus [
         v.trigger .item1_forcibleSeizureWhenVictimHoldsOn,
         v.trigger .item2_crowdingRammingOrForcingDown,
         v.trigger .item3_knowinglyRecklessForcibleSeizureCausingMinorInjuryOrWorse])⟩

/-- 第267条抢夺案件综合事实记录（整合数额、多次抢夺、第2条十项情节、致重伤/自杀/死亡后果、第267条第2款凶器携带、第6条驾车强夺及转化后第263条加重标记）。 -/
@[legal_model] structure Art267Facts where
  snatchingConduct : FactStatus
  amountFen : Nat
  repeatedSnatching : FactStatus
  halfEntryPlot : SnatchingHalfEntryPlot → FactStatus
  causedSeriousInjury : FactStatus
  causedSuicide : FactStatus
  causedDeath : FactStatus
  carriedOnPersonStateProhibitedWeapon : FactStatus
  carriedOtherDangerousInstrument : FactStatus
  carriedForPurposeOfCrime : FactStatus
  drivingVehicleToSeizeProperty : FactStatus
  vehicleRobberyTrigger : VehicleSnatchRobberyTrigger → FactStatus
  otherArt263AggravationIfConverted : FactStatus

/-- 从 `Art267Facts` 投影第267条第2款携带凶器抢夺子事实。 -/
@[legal_model] def projectArmedSnatching (f : Art267Facts) : ArmedSnatchingFacts :=
  { snatchingConduct := f.snatchingConduct
    carriedOnPersonStateProhibitedWeapon := f.carriedOnPersonStateProhibitedWeapon
    carriedOtherDangerousInstrument := f.carriedOtherDangerousInstrument
    carriedForPurposeOfCrime := f.carriedForPurposeOfCrime }

/-- 从 `Art267Facts` 投影 `法释〔2013〕25号` 第6条驾车夺取转抢劫子事实。 -/
@[legal_model] def projectVehicleSnatch (f : Art267Facts) : VehicleSnatchFacts :=
  { drivingVehicleToSeizeProperty := f.drivingVehicleToSeizeProperty
    trigger := f.vehicleRobberyTrigger }

/-- `法释〔2013〕25号` 第2条结合第267条第1款的基础档门槛判定（多次抢夺、全额达“数额较大”、或具第2条十项情形之一且达“数额较大”50%：`largerFloorFen ≤ 2 * amountFen`）。 -/
@[legal_model] def snatchingLargerEntryCheck :
    LegalModel (SnatchingRegionalThresholds → Art267Facts → FactStatus) :=
  ⟨{ source := snatchingHalfEntryPlots.reading.source
     supporting :=
       snatchingHalfEntryPlots.reading.supporting ++
       [⟨validSnatchingThresholds.reading.source, .authoritativeInterpretation, "前条规定的数额较大幅度。"⟩,
        ⟨propertyCustodialTiers.reading.source, .relatedProvision, "刑法第267条第1款数额较大或者多次抢夺基础入罪条件。"⟩]
     methods := [.literal, .systematic]
     conclusion := "省际标准合法时，多次抢夺、抢夺数额达较大标准（`largerFloorFen ≤ amountFen`），或具有第2条十项情形之一且数额达较大标准百分之五十（`largerFloorFen ≤ 2 * amountFen`），满足第267条第1款基础入罪条件。"
     scopeNote := "采用整数交叉相乘 `largerFloorFen ≤ 2 * amountFen` 精确判定50%，消除奇数分整除截断误差；省际标准越界时返回 `.undetermined`。"
     externalFacts := ["省际数额较大标准、实际抢夺数额（分）、多次抢夺事实及第2条十项情形。"] },
   fun t f =>
     if validSnatchingThresholds.expected t then
       let fullLarger := FactStatus.ofBool (decide (t.largerFloorFen ≤ f.amountFen))
       let halfLarger :=
         (anySnatchingPlotItems1To10 f.halfEntryPlot).and
           (FactStatus.ofBool (decide (t.largerFloorFen ≤ 2 * f.amountFen)))
       f.repeatedSnatching.or (fullLarger.or halfLarger)
     else .undetermined⟩

/-- `法释〔2013〕25号` 第3条“其他严重情节”判定：导致他人重伤、导致他人自杀，或具有第2条第（三）至（十）项情形之一且数额达“数额巨大”50%（`hugeFloorFen ≤ 2 * amountFen`）。 -/
@[legal_model] def snatchingOtherSeriousCheck :
    LegalModel (SnatchingRegionalThresholds → Art267Facts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
        "2013-11-18", 3, "1"⟩,
        "抢夺公私财物，具有下列情形之一的，应当认定为刑法第二百六十七条规定的“其他严重情节”："⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
          "2013-11-18", 3, "1.1"⟩, "（一）导致他人重伤的；"⟩,
        .authoritativeInterpretation, "第3条第1项导致他人重伤。"⟩,
       ⟨⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
          "2013-11-18", 3, "1.2"⟩, "（二）导致他人自杀的；"⟩,
        .authoritativeInterpretation, "第3条第2项导致他人自杀。"⟩,
       ⟨⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
          "2013-11-18", 3, "1.3"⟩,
        "（三）具有本解释第二条第三项至第十项规定的情形之一，数额达到本解释第一条规定的“数额巨大”百分之五十的。"⟩,
        .authoritativeInterpretation, "第3条第3项限定第2条第3至10项加数额巨大50%折半升入第二档。"⟩,
       ⟨validSnatchingThresholds.reading.source, .authoritativeInterpretation, "第1条数额巨大省际标准。"⟩,
       ⟨propertyCustodialTiers.reading.source, .relatedProvision, "刑法第267条第1款第二档其他严重情节。"⟩]
     methods := [.literal, .systematic]
     conclusion := "其他严重情节限于导致他人重伤、导致他人自杀，或兼具第2条第（三）至（十）项之一与数额达巨大标准50%（`hugeFloorFen ≤ 2 * amountFen`）；仅具第2条第（一）或（二）项前科劣迹者不适用50%折半升入第二档。"
     scopeNote := "省际标准不合法时返回 `.undetermined`。"
     externalFacts := ["省际数额巨大标准、抢夺数额（分）、致人重伤或自杀后果、第2条第（三）至（十）项情节。"] },
   fun t f =>
     if validSnatchingThresholds.expected t then
       let halfHuge :=
         (anySnatchingPlotItems3To10 f.halfEntryPlot).and
           (FactStatus.ofBool (decide (t.hugeFloorFen ≤ 2 * f.amountFen)))
       f.causedSeriousInjury.or (f.causedSuicide.or halfHuge)
     else .undetermined⟩

/-- `法释〔2013〕25号` 第4条“其他特别严重情节”判定：导致他人死亡，或具有第2条第（三）至（十）项情形之一且数额达“数额特别巨大”50%（`especiallyHugeFloorFen ≤ 2 * amountFen`）。 -/
@[legal_model] def snatchingOtherEspeciallySeriousCheck :
    LegalModel (SnatchingRegionalThresholds → Art267Facts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
        "2013-11-18", 4, "1"⟩,
        "抢夺公私财物，具有下列情形之一的，应当认定为刑法第二百六十七条规定的“其他特别严重情节”："⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
          "2013-11-18", 4, "1.1"⟩, "（一）导致他人死亡的；"⟩,
        .authoritativeInterpretation, "第4条第1项导致他人死亡。"⟩,
       ⟨⟨⟨.pending "fashi_2013_25" "最高人民法院、最高人民检察院关于办理抢夺刑事案件适用法律若干问题的解释",
          "2013-11-18", 4, "1.2"⟩,
        "（二）具有本解释第二条第三项至第十项规定的情形之一，数额达到本解释第一条规定的“数额特别巨大”百分之五十的。"⟩,
        .authoritativeInterpretation, "第4条第2项限定第2条第3至10项加数额特别巨大50%折半升入第三档。"⟩,
       ⟨validSnatchingThresholds.reading.source, .authoritativeInterpretation, "第1条数额特别巨大省际标准。"⟩,
       ⟨propertyCustodialTiers.reading.source, .relatedProvision, "刑法第267条第1款第三档其他特别严重情节。"⟩]
     methods := [.literal, .systematic]
     conclusion := "其他特别严重情节限于导致他人死亡，或兼具第2条第（三）至（十）项之一与数额达特别巨大标准50%（`especiallyHugeFloorFen ≤ 2 * amountFen`）；仅具第2条第（一）或（二）项者同样不触发第三档折半升档。"
     scopeNote := "省际标准不合法时返回 `.undetermined`。"
     externalFacts := ["省际数额特别巨大标准、抢夺数额（分）、致人死亡后果、第2条第（三）至（十）项情节。"] },
   fun t f =>
     if validSnatchingThresholds.expected t then
       let halfEspHuge :=
         (anySnatchingPlotItems3To10 f.halfEntryPlot).and
           (FactStatus.ofBool (decide (t.especiallyHugeFloorFen ≤ 2 * f.amountFen)))
       f.causedDeath.or halfEspHuge
     else .undetermined⟩

/-- 第267条已构成犯罪案件的四类法定处断路径（纯抢夺三档 vs. 依法转按第263条抢劫罪定罪处罚）。 -/
@[legal_model, legal_non_action] inductive Art267Disposition where
  | snatchingTier1LargerOrRepeated
  | snatchingTier2HugeOrSerious
  | snatchingTier3EspeciallyHugeOrSerious
  | convertedToArt263Robbery
  deriving DecidableEq, Repr

@[legal_model] def art267Dispositions : LegalModel (List Art267Disposition) :=
  ⟨{ source := propertyCustodialTiers.reading.source
     supporting := [
       ⟨qualifiesArmedSnatchingConversion.reading.source, .relatedProvision,
        "第267条第2款携带凶器抢夺依照第263条抢劫罪定罪处罚。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第267条覆盖普通抢夺三档（数额较大或多次抢夺、数额巨大或其他严重情节、数额特别巨大或其他特别严重情节）与转依第263条抢劫罪定罪处罚四类入罪处断结论。"
     scopeNote := "未达入罪门槛或事实未决的案件不产生上述四类有罪处断。" },
   [.snatchingTier1LargerOrRepeated,
    .snatchingTier2HugeOrSerious,
    .snatchingTier3EspeciallyHugeOrSerious,
    .convertedToArt263Robbery]⟩

@[legal_model] def art267DispositionTerms :
    LegalModel.EnumerationMapping art267Dispositions :=
  { entries := [
      ("数额较大的，或者多次抢夺的", [.snatchingTier1LargerOrRepeated]),
      ("数额巨大或者有其他严重情节的", [.snatchingTier2HugeOrSerious]),
      ("数额特别巨大或者有其他特别严重情节的", [.snatchingTier3EspeciallyHugeOrSerious]),
      ("依照本法第二百六十三条的规定定罪处罚", [.convertedToArt263Robbery])] }

/-- 第267条转化抢劫、第三档、第二档、第一档三值辅助计算。 -/
@[legal_model] def art267ConversionStatus (f : Art267Facts) : FactStatus :=
  (qualifiesArmedSnatchingConversion.expected (projectArmedSnatching f)).or
    (qualifiesVehicleRobberyConversion.expected (projectVehicleSnatch f))

@[legal_model] def art267Tier3Status (t : SnatchingRegionalThresholds) (f : Art267Facts) :
    FactStatus :=
  if validSnatchingThresholds.expected t then
    (FactStatus.ofBool (decide (t.especiallyHugeFloorFen ≤ f.amountFen))).or
      (snatchingOtherEspeciallySeriousCheck.expected t f)
  else .undetermined

@[legal_model] def art267Tier2Status (t : SnatchingRegionalThresholds) (f : Art267Facts) :
    FactStatus :=
  if validSnatchingThresholds.expected t then
    (FactStatus.ofBool (decide (t.hugeFloorFen ≤ f.amountFen))).or
      (snatchingOtherSeriousCheck.expected t f)
  else .undetermined

/-- 第267条（含抢夺罪及携带凶器/驾车强夺转化抢劫）整体入罪三值判定。 -/
@[legal_model] def art267Conviction :
    LegalModel (SnatchingRegionalThresholds → Art267Facts → FactStatus) :=
  ⟨{ source := propertyCustodialTiers.reading.source
     supporting := [
       ⟨qualifiesArmedSnatchingConversion.reading.source, .relatedProvision, "第267条第2款携带凶器抢夺入罪（不受数额较大限制）。"⟩,
       ⟨vehicleSnatchRobberyTriggers.reading.source, .authoritativeInterpretation, "法释〔2013〕25号第6条驾车强夺以抢劫罪论处。"⟩,
       ⟨validSnatchingThresholds.reading.source, .authoritativeInterpretation, "法释〔2013〕25号第1条抢夺数额标准。"⟩]
     methods := [.literal, .systematic]
     conclusion := "实施夺取财物行为后，若满足携带凶器抢夺或第6条驾车强行夺取转化条件，无须核对数额较大门槛即成立犯罪；否则须在合法省际数额标准下满足第267条第1款三档条件之一。"
     scopeNote := "转化路径确证时即使省际数额参数未定亦直接确证入罪。"
     externalFacts := ["夺取行为、凶器或驾车强夺转化事实、省际数额标准及数额/情节事实。"] },
   fun t f =>
     f.snatchingConduct.and
       ((art267ConversionStatus f).or
         (anyStatus [
           art267Tier3Status t f,
           art267Tier2Status t f,
           snatchingLargerEntryCheck.expected t f]))⟩

/-- 第267条具体罪名与档位路由：
转化抢劫优先于纯抢夺分档；纯抢夺内部按第三档 → 第二档 → 第一档重档优先且高档未决阻断降档（fail-closed）。 -/
@[legal_model] def art267Disposition :
    LegalModel (SnatchingRegionalThresholds → Art267Facts → Option Art267Disposition) :=
  ⟨{ source := propertyCustodialTiers.reading.source
     supporting := [
       ⟨qualifiesArmedSnatchingConversion.reading.source, .relatedProvision, "第267条第2款转化第263条。"⟩,
       ⟨vehicleSnatchRobberyTriggers.reading.source, .authoritativeInterpretation, "法释〔2013〕25号第6条转化第263条。"⟩,
       ⟨validSnatchingThresholds.reading.source, .authoritativeInterpretation, "法释〔2013〕25号第1条三档数额标准。"⟩,
       ⟨snatchingHalfEntryPlots.reading.source, .authoritativeInterpretation, "法释〔2013〕25号第2条50%入罪规则。"⟩,
       ⟨snatchingOtherSeriousCheck.reading.source, .authoritativeInterpretation, "法释〔2013〕25号第3条其他严重情节。"⟩,
       ⟨snatchingOtherEspeciallySeriousCheck.reading.source, .authoritativeInterpretation, "法释〔2013〕25号第4条其他特别严重情节。"⟩]
     methods := [.literal, .systematic]
     conclusion := "优先审查是否触发携带凶器或驾车强夺转定抢劫罪；在确认不转化且省际标准合法后，按特别巨大/特别严重（第三档）→ 巨大/严重（第二档）→ 较大/多次/折半（第一档）依次选档。"
     scopeNote := "任何前置更高顺位路径处于 `.undetermined` 时均返回 `none`。"
     externalFacts := ["抢夺行为、转化要件、省际三档标准及抢夺数额与加重情节。"] },
   fun t f =>
     if f.snatchingConduct = .established then
       match art267ConversionStatus f with
       | .established => some .convertedToArt263Robbery
       | .undetermined => none
       | .negated =>
         match art267Tier3Status t f with
         | .established => some .snatchingTier3EspeciallyHugeOrSerious
         | .undetermined => none
         | .negated =>
           match art267Tier2Status t f with
           | .established => some .snatchingTier2HugeOrSerious
           | .undetermined => none
           | .negated =>
             match snatchingLargerEntryCheck.expected t f with
             | .established => some .snatchingTier1LargerOrRepeated
             | _ => none
     else none⟩

/-- 第267条最终法定刑幅度映射（含转化至第263条后的基础档/致人重伤死亡等加重档衔接）。 -/
@[legal_model] def art267Sentencing :
    LegalModel (SnatchingRegionalThresholds → Art267Facts → Option SentenceBand) :=
  ⟨{ source := propertyCustodialTiers.reading.source
     supporting := [
       ⟨qualifiesArmedSnatchingConversion.reading.source, .relatedProvision, "第267条第2款转依第263条量刑。"⟩,
       ⟨fixedTermMonthBounds.reading.source, .relatedProvision, "第263条基础档与加重档法定刑。"⟩]
     methods := [.literal, .systematic]
     conclusion := "纯抢夺三档分别对应三年以下（并或单处罚金）、三至十年（并处罚金）、十年以上或无期（并处罚金或没收财产）；转化为抢劫罪的，按是否存在致人重伤、死亡或第263条其他加重情形适用第263条基础档或加重档。"
     scopeNote := "转化抢劫中 `causedSeriousInjury`、`causedDeath` 或 `otherArt263AggravationIfConverted` 任一成立即进入第263条加重档。"
     externalFacts := ["第267条处断路径及转化抢劫案件是否兼具第263条八项加重情形。"] },
   fun t f =>
     match art267Disposition.expected t f with
     | none => none
     | some .snatchingTier1LargerOrRepeated =>
       some ⟨.upToThreeYearsControlOrDetention, some .concurrentOrStandaloneFine⟩
     | some .snatchingTier2HugeOrSerious =>
       some ⟨.threeToTenYears, some .mandatoryConcurrentFine⟩
     | some .snatchingTier3EspeciallyHugeOrSerious =>
       some ⟨.tenYearsOrMoreOrLife, some .concurrentFineOrConfiscation⟩
     | some .convertedToArt263Robbery =>
       let robAgg :=
         anyStatus [f.causedSeriousInjury, f.causedDeath, f.otherArt263AggravationIfConverted]
       match robAgg with
       | .established => some ⟨.tenYearsOrMoreLifeOrDeath, some .concurrentFineOrConfiscation⟩
       | .negated => some ⟨.threeToTenYears, some .mandatoryConcurrentFine⟩
       | .undetermined => none⟩

@[legal_auxiliary "第267条纯抢夺档位单调序数编码（未入罪记0，第一至三档记1至3），仅供证明纯抢夺档位随数额单调不减"]
def snatchingDispositionRank : Option Art267Disposition → Nat
  | none => 0
  | some .snatchingTier1LargerOrRepeated => 1
  | some .snatchingTier2HugeOrSerious => 2
  | some .snatchingTier3EspeciallyHugeOrSerious => 3
  | some .convertedToArt263Robbery => 4

theorem validSnatchingThresholds_iff_and_strict_separation (t : SnatchingRegionalThresholds) :
    (validSnatchingThresholds.expected t = true ↔
      100_000 ≤ t.largerFloorFen ∧ t.largerFloorFen ≤ 300_000 ∧
      3_000_000 ≤ t.hugeFloorFen ∧ t.hugeFloorFen ≤ 8_000_000 ∧
      20_000_000 ≤ t.especiallyHugeFloorFen ∧ t.especiallyHugeFloorFen ≤ 40_000_000) ∧
    (validSnatchingThresholds.expected t = true →
      2 * t.largerFloorFen < t.hugeFloorFen ∧
      2 * t.hugeFloorFen < t.especiallyHugeFloorFen) ∧
    validSnatchingThresholds.expected ⟨100_000, 3_000_000, 20_000_000⟩ = true ∧
    validSnatchingThresholds.expected ⟨300_000, 8_000_000, 40_000_000⟩ = true ∧
    validSnatchingThresholds.expected ⟨99_999, 3_000_000, 20_000_000⟩ = false ∧
    validSnatchingThresholds.expected ⟨300_001, 3_000_000, 20_000_000⟩ = false ∧
    validSnatchingThresholds.expected ⟨100_000, 2_999_999, 20_000_000⟩ = false ∧
    validSnatchingThresholds.expected ⟨100_000, 8_000_001, 20_000_000⟩ = false ∧
    validSnatchingThresholds.expected ⟨100_000, 3_000_000, 19_999_999⟩ = false ∧
    validSnatchingThresholds.expected ⟨100_000, 3_000_000, 40_000_001⟩ = false := by
  refine ⟨?_, ?_, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  · dsimp only [validSnatchingThresholds]
    exact decide_eq_true_iff
  · intro hValid
    dsimp only [validSnatchingThresholds] at hValid
    have h := of_decide_eq_true hValid
    omega

theorem snatchingLargerEntry_iff_and_halfAmount_boundaries
    (t : SnatchingRegionalThresholds) (f : Art267Facts) :
    (snatchingLargerEntryCheck.expected t f = .established ↔
      validSnatchingThresholds.expected t = true ∧
      (f.repeatedSnatching = .established ∨
       t.largerFloorFen ≤ f.amountFen ∨
       ((∃ p : SnatchingHalfEntryPlot, f.halfEntryPlot p = .established) ∧
        t.largerFloorFen ≤ 2 * f.amountFen))) ∧
    -- 无第2条从严情形时：99_999分否定、100_000分成立（以省际起点1000元=100_000分为例）
    (let base : Art267Facts := {
       snatchingConduct := .established
       amountFen := 99_999
       repeatedSnatching := .negated
       halfEntryPlot := fun _ => .negated
       causedSeriousInjury := .negated
       causedSuicide := .negated
       causedDeath := .negated
       carriedOnPersonStateProhibitedWeapon := .negated
       carriedOtherDangerousInstrument := .negated
       carriedForPurposeOfCrime := .negated
       drivingVehicleToSeizeProperty := .negated
       vehicleRobberyTrigger := fun _ => .negated
       otherArt263AggravationIfConverted := .negated
     }
     let tMin : SnatchingRegionalThresholds := ⟨100_000, 3_000_000, 20_000_000⟩
     let tOdd : SnatchingRegionalThresholds := ⟨100_001, 3_000_000, 20_000_000⟩
     snatchingLargerEntryCheck.expected tMin base = .negated ∧
     snatchingLargerEntryCheck.expected tMin { base with amountFen := 100_000 } = .established ∧
     -- 具第2条任一情形时：49_999分（2*49_999=99_998 < 100_000）否定，50_000分（500元）精确入罪
     snatchingLargerEntryCheck.expected tMin {
       base with
       amountFen := 49_999
       halfEntryPlot := fun | .item1_priorRobberySnatchingOrLootingCriminalPenalty => .established | _ => .negated
     } = .negated ∧
     snatchingLargerEntryCheck.expected tMin {
       base with
       amountFen := 50_000
       halfEntryPlot := fun | .item1_priorRobberySnatchingOrLootingCriminalPenalty => .established | _ => .negated
     } = .established ∧
     -- 奇数分标准 100_001 分交叉相乘零截断验证：2*50_000=100_000 < 100_001 否定，2*50_001=100_002 ≥ 100_001 成立
     snatchingLargerEntryCheck.expected tOdd {
       base with
       amountFen := 50_000
       halfEntryPlot := fun | .item2_priorSnatchingOrLootingAdminPenaltyWithinOneYear => .established | _ => .negated
     } = .negated ∧
     snatchingLargerEntryCheck.expected tOdd {
       base with
       amountFen := 50_001
       halfEntryPlot := fun | .item2_priorSnatchingOrLootingAdminPenaltyWithinOneYear => .established | _ => .negated
     } = .established) := by
  refine ⟨?_, rfl, rfl, rfl, rfl, rfl, rfl⟩
  dsimp only [snatchingLargerEntryCheck]
  by_cases hVal : validSnatchingThresholds.expected t = true
  · simp only [hVal, ↓reduceIte, or_established_iff, FactStatus.and_eq_established_iff, true_and]
    have hPlotIff :
        anySnatchingPlotItems1To10 f.halfEntryPlot = .established ↔
          ∃ p : SnatchingHalfEntryPlot, f.halfEntryPlot p = .established := by
      simp only [anySnatchingPlotItems1To10, anySnatchingPlotItems3To10, anyStatus,
        or_established_iff, reduceCtorEq, or_false]
      constructor
      · intro h
        rcases h with h1 | h2 | h3 | h4 | h5 | h6 | h7 | h8 | h9 | h10
        · exact ⟨.item1_priorRobberySnatchingOrLootingCriminalPenalty, h1⟩
        · exact ⟨.item2_priorSnatchingOrLootingAdminPenaltyWithinOneYear, h2⟩
        · exact ⟨.item3_threeOrMoreSnatchingsWithinOneYear, h3⟩
        · exact ⟨.item4_drivingMotorOrNonMotorVehicle, h4⟩
        · exact ⟨.item5_organizingOrControllingMinors, h5⟩
        · exact ⟨.item6_targetingVulnerableVictims, h6⟩
        · exact ⟨.item7_snatchingPatientsOrRelativesInHospital, h7⟩
        · exact ⟨.item8_snatchingDisasterReliefOrSupportFunds, h8⟩
        · exact ⟨.item9_duringEmergenciesAtIncidentSite, h9⟩
        · exact ⟨.item10_causingMinorInjuryOrMentalDisorder, h10⟩
      · rintro ⟨p, hp⟩
        cases p <;> simp [hp]
    have hFullIff :
        FactStatus.ofBool (decide (t.largerFloorFen ≤ f.amountFen)) = .established ↔
          t.largerFloorFen ≤ f.amountFen := by
      by_cases h : t.largerFloorFen ≤ f.amountFen <;> simp [FactStatus.ofBool, h]
    have hHalfIff :
        FactStatus.ofBool (decide (t.largerFloorFen ≤ 2 * f.amountFen)) = .established ↔
          t.largerFloorFen ≤ 2 * f.amountFen := by
      by_cases h : t.largerFloorFen ≤ 2 * f.amountFen <;> simp [FactStatus.ofBool, h]
    rw [hPlotIff, hFullIff, hHalfIff]
  · simp [hVal]

theorem snatchingEscalation_items12_vs_items3to10_asymmetry
    (t : SnatchingRegionalThresholds) (f : Art267Facts) :
    (snatchingOtherSeriousCheck.expected t f = .established ↔
      validSnatchingThresholds.expected t = true ∧
      (f.causedSeriousInjury = .established ∨
       f.causedSuicide = .established ∨
       ((∃ p : SnatchingHalfEntryPlot,
          p ≠ .item1_priorRobberySnatchingOrLootingCriminalPenalty ∧
          p ≠ .item2_priorSnatchingOrLootingAdminPenaltyWithinOneYear ∧
          f.halfEntryPlot p = .established) ∧
        t.hugeFloorFen ≤ 2 * f.amountFen))) ∧
    (snatchingOtherEspeciallySeriousCheck.expected t f = .established ↔
      validSnatchingThresholds.expected t = true ∧
      (f.causedDeath = .established ∨
       ((∃ p : SnatchingHalfEntryPlot,
          p ≠ .item1_priorRobberySnatchingOrLootingCriminalPenalty ∧
          p ≠ .item2_priorSnatchingOrLootingAdminPenaltyWithinOneYear ∧
          f.halfEntryPlot p = .established) ∧
        t.especiallyHugeFloorFen ≤ 2 * f.amountFen))) ∧
    -- 法定非对称性证明：同样抢夺15,000元（1_500_000分，达3万元数额巨大之50%）与100,000元（10_000_000分，达20万元特别巨大之50%），
    -- 第2条第（一）（二）项前科/行政处罚不触发升档，而第（四）项驾车抢夺精确触发升档（差1分即不升档）
    (let tMin : SnatchingRegionalThresholds := ⟨100_000, 3_000_000, 20_000_000⟩
     let base : Art267Facts := {
       snatchingConduct := .established
       amountFen := 1_500_000
       repeatedSnatching := .negated
       halfEntryPlot := fun _ => .negated
       causedSeriousInjury := .negated
       causedSuicide := .negated
       causedDeath := .negated
       carriedOnPersonStateProhibitedWeapon := .negated
       carriedOtherDangerousInstrument := .negated
       carriedForPurposeOfCrime := .negated
       drivingVehicleToSeizeProperty := .negated
       vehicleRobberyTrigger := fun _ => .negated
       otherArt263AggravationIfConverted := .negated
     }
     -- 第（一）（二）项在1_500_000分与10_000_000分均不构成“其他严重情节”或“其他特别严重情节”
     snatchingOtherSeriousCheck.expected tMin {
       base with
       halfEntryPlot := fun
         | .item1_priorRobberySnatchingOrLootingCriminalPenalty => .established
         | .item2_priorSnatchingOrLootingAdminPenaltyWithinOneYear => .established
         | _ => .negated
     } = .negated ∧
     snatchingOtherEspeciallySeriousCheck.expected tMin {
       base with
       amountFen := 10_000_000
       halfEntryPlot := fun
         | .item1_priorRobberySnatchingOrLootingCriminalPenalty => .established
         | .item2_priorSnatchingOrLootingAdminPenaltyWithinOneYear => .established
         | _ => .negated
     } = .negated ∧
     -- 第（四）项驾车抢夺在1_499_999分不升第二档，在1_500_000分精确升入“其他严重情节”
     snatchingOtherSeriousCheck.expected tMin {
       base with
       amountFen := 1_499_999
       halfEntryPlot := fun | .item4_drivingMotorOrNonMotorVehicle => .established | _ => .negated
     } = .negated ∧
     snatchingOtherSeriousCheck.expected tMin {
       base with
       amountFen := 1_500_000
       halfEntryPlot := fun | .item4_drivingMotorOrNonMotorVehicle => .established | _ => .negated
     } = .established ∧
     -- 第（六）项抢夺弱势群体在9_999_999分不升第三档，在10_000_000分精确升入“其他特别严重情节”
     snatchingOtherEspeciallySeriousCheck.expected tMin {
       base with
       amountFen := 9_999_999
       halfEntryPlot := fun | .item6_targetingVulnerableVictims => .established | _ => .negated
     } = .negated ∧
     snatchingOtherEspeciallySeriousCheck.expected tMin {
       base with
       amountFen := 10_000_000
       halfEntryPlot := fun | .item6_targetingVulnerableVictims => .established | _ => .negated
     } = .established) := by
  have hItems3To10 :
      anySnatchingPlotItems3To10 f.halfEntryPlot = .established ↔
        ∃ p : SnatchingHalfEntryPlot,
          p ≠ .item1_priorRobberySnatchingOrLootingCriminalPenalty ∧
          p ≠ .item2_priorSnatchingOrLootingAdminPenaltyWithinOneYear ∧
          f.halfEntryPlot p = .established := by
    simp only [anySnatchingPlotItems3To10, anyStatus, or_established_iff, reduceCtorEq, or_false]
    constructor
    · intro h
      rcases h with h3 | h4 | h5 | h6 | h7 | h8 | h9 | h10
      · exact ⟨.item3_threeOrMoreSnatchingsWithinOneYear, by decide, by decide, h3⟩
      · exact ⟨.item4_drivingMotorOrNonMotorVehicle, by decide, by decide, h4⟩
      · exact ⟨.item5_organizingOrControllingMinors, by decide, by decide, h5⟩
      · exact ⟨.item6_targetingVulnerableVictims, by decide, by decide, h6⟩
      · exact ⟨.item7_snatchingPatientsOrRelativesInHospital, by decide, by decide, h7⟩
      · exact ⟨.item8_snatchingDisasterReliefOrSupportFunds, by decide, by decide, h8⟩
      · exact ⟨.item9_duringEmergenciesAtIncidentSite, by decide, by decide, h9⟩
      · exact ⟨.item10_causingMinorInjuryOrMentalDisorder, by decide, by decide, h10⟩
    · rintro ⟨p, hne1, hne2, hp⟩
      cases p
      · exact False.elim (hne1 rfl)
      · exact False.elim (hne2 rfl)
      all_goals simp [hp]
  refine ⟨?_, ?_, rfl, rfl, rfl, rfl, rfl, rfl⟩
  · dsimp only [snatchingOtherSeriousCheck]
    by_cases hVal : validSnatchingThresholds.expected t = true
    · simp only [hVal, ↓reduceIte, or_established_iff, FactStatus.and_eq_established_iff, true_and]
      have hHalf :
          FactStatus.ofBool (decide (t.hugeFloorFen ≤ 2 * f.amountFen)) = .established ↔
            t.hugeFloorFen ≤ 2 * f.amountFen := by
        by_cases h : t.hugeFloorFen ≤ 2 * f.amountFen <;> simp [FactStatus.ofBool, h]
      rw [hItems3To10, hHalf]
    · simp [hVal]
  · dsimp only [snatchingOtherEspeciallySeriousCheck]
    by_cases hVal : validSnatchingThresholds.expected t = true
    · simp only [hVal, ↓reduceIte, or_established_iff, FactStatus.and_eq_established_iff, true_and]
      have hHalf :
          FactStatus.ofBool (decide (t.especiallyHugeFloorFen ≤ 2 * f.amountFen)) = .established ↔
            t.especiallyHugeFloorFen ≤ 2 * f.amountFen := by
        by_cases h : t.especiallyHugeFloorFen ≤ 2 * f.amountFen <;> simp [FactStatus.ofBool, h]
      rw [hItems3To10, hHalf]
    · simp [hVal]

theorem armedSnatching_twoProng_conversion_iff (a : ArmedSnatchingFacts) :
    (qualifiesArmedSnatchingConversion.expected a = .established ↔
      a.snatchingConduct = .established ∧
      (a.carriedOnPersonStateProhibitedWeapon = .established ∨
       (a.carriedOtherDangerousInstrument = .established ∧
        a.carriedForPurposeOfCrime = .established))) ∧
    -- 随身携带管制刀具等国家禁止个人携带器械抢夺，不问是否专为犯罪携带，直接转化抢劫罪
    qualifiesArmedSnatchingConversion.expected {
      snatchingConduct := .established
      carriedOnPersonStateProhibitedWeapon := .established
      carriedOtherDangerousInstrument := .negated
      carriedForPurposeOfCrime := .negated
    } = .established ∧
    -- 携带非国家禁止的日常器械（如刚买的菜刀）但非为实施犯罪而携带，不按第267条第2款转化
    qualifiesArmedSnatchingConversion.expected {
      snatchingConduct := .established
      carriedOnPersonStateProhibitedWeapon := .negated
      carriedOtherDangerousInstrument := .established
      carriedForPurposeOfCrime := .negated
    } = .negated ∧
    -- 为实施犯罪而携带铁棍、菜刀等其他器械抢夺，转化为第263条抢劫罪
    qualifiesArmedSnatchingConversion.expected {
      snatchingConduct := .established
      carriedOnPersonStateProhibitedWeapon := .negated
      carriedOtherDangerousInstrument := .established
      carriedForPurposeOfCrime := .established
    } = .established := by
  refine ⟨?_, rfl, rfl, rfl⟩
  simp [qualifiesArmedSnatchingConversion, FactStatus.and_eq_established_iff, or_established_iff]

theorem vehicleRobberyConversion_iff_and_mereVehicleSnatch_contrast (v : VehicleSnatchFacts) :
    (qualifiesVehicleRobberyConversion.expected v = .established ↔
      v.drivingVehicleToSeizeProperty = .established ∧
      (v.trigger .item1_forcibleSeizureWhenVictimHoldsOn = .established ∨
       v.trigger .item2_crowdingRammingOrForcingDown = .established ∨
       v.trigger .item3_knowinglyRecklessForcibleSeizureCausingMinorInjuryOrWorse =
         .established)) ∧
    -- 单纯驾驶机动车夺取财物但无拖拽强夺、逼挤撞击逼倒或放任致轻伤以上情形的，不转定抢劫罪
    qualifiesVehicleRobberyConversion.expected {
      drivingVehicleToSeizeProperty := .established
      trigger := fun _ => .negated
    } = .negated ∧
    -- 夺取时因被害人不放手仍驾车强行夺取（第6条第1项），哪怕财物价值0分亦直接转定抢劫罪
    qualifiesVehicleRobberyConversion.expected {
      drivingVehicleToSeizeProperty := .established
      trigger := fun | .item1_forcibleSeizureWhenVictimHoldsOn => .established | _ => .negated
    } = .established := by
  refine ⟨?_, rfl, rfl⟩
  simp only [qualifiesVehicleRobberyConversion, FactStatus.and_eq_established_iff,
    anyStatus, or_established_iff, reduceCtorEq, or_false]

theorem art267Disposition_and_sentencing_iff
    (t : SnatchingRegionalThresholds) (f : Art267Facts) :
    (art267Disposition.expected t f = some .convertedToArt263Robbery ↔
      f.snatchingConduct = .established ∧ art267ConversionStatus f = .established) ∧
    (art267Disposition.expected t f = some .snatchingTier3EspeciallyHugeOrSerious ↔
      f.snatchingConduct = .established ∧
      art267ConversionStatus f = .negated ∧
      art267Tier3Status t f = .established) ∧
    (art267Disposition.expected t f = some .snatchingTier2HugeOrSerious ↔
      f.snatchingConduct = .established ∧
      art267ConversionStatus f = .negated ∧
      art267Tier3Status t f = .negated ∧
      art267Tier2Status t f = .established) ∧
    (art267Disposition.expected t f = some .snatchingTier1LargerOrRepeated ↔
      f.snatchingConduct = .established ∧
      art267ConversionStatus f = .negated ∧
      art267Tier3Status t f = .negated ∧
      art267Tier2Status t f = .negated ∧
      snatchingLargerEntryCheck.expected t f = .established) ∧
    -- 零数额携带管制刀具抢夺：直接进入第263条抢劫罪基础档（36至120个月并处罚金），若致人重伤则进入第263条加重档
    (let tMin : SnatchingRegionalThresholds := ⟨100_000, 3_000_000, 20_000_000⟩
     let armedZero : Art267Facts := {
       snatchingConduct := .established
       amountFen := 0
       repeatedSnatching := .negated
       halfEntryPlot := fun _ => .negated
       causedSeriousInjury := .negated
       causedSuicide := .negated
       causedDeath := .negated
       carriedOnPersonStateProhibitedWeapon := .established
       carriedOtherDangerousInstrument := .negated
       carriedForPurposeOfCrime := .negated
       drivingVehicleToSeizeProperty := .negated
       vehicleRobberyTrigger := fun _ => .negated
       otherArt263AggravationIfConverted := .negated
     }
     art267Conviction.expected tMin armedZero = .established ∧
     art267Sentencing.expected tMin armedZero =
       some ⟨.threeToTenYears, some .mandatoryConcurrentFine⟩ ∧
     art267Sentencing.expected tMin { armedZero with causedSeriousInjury := .established } =
       some ⟨.tenYearsOrMoreLifeOrDeath, some .concurrentFineOrConfiscation⟩ ∧
     art267Sentencing.expected tMin { armedZero with causedSeriousInjury := .undetermined } =
       none) := by
  refine ⟨?_, ?_, ?_, ?_, rfl, rfl, rfl, rfl⟩
  · by_cases hS : f.snatchingConduct = .established
    · cases hC : art267ConversionStatus f <;>
        cases h3 : art267Tier3Status t f <;>
        cases h2 : art267Tier2Status t f <;>
        cases h1 : snatchingLargerEntryCheck.expected t f <;>
        simp [art267Disposition, hS, hC, h3, h2, h1]
    · simp [art267Disposition, hS]
  · by_cases hS : f.snatchingConduct = .established
    · cases hC : art267ConversionStatus f <;>
        cases h3 : art267Tier3Status t f <;>
        cases h2 : art267Tier2Status t f <;>
        cases h1 : snatchingLargerEntryCheck.expected t f <;>
        simp [art267Disposition, hS, hC, h3, h2, h1]
    · simp [art267Disposition, hS]
  · by_cases hS : f.snatchingConduct = .established
    · cases hC : art267ConversionStatus f <;>
        cases h3 : art267Tier3Status t f <;>
        cases h2 : art267Tier2Status t f <;>
        cases h1 : snatchingLargerEntryCheck.expected t f <;>
        simp [art267Disposition, hS, hC, h3, h2, h1]
    · simp [art267Disposition, hS]
  · by_cases hS : f.snatchingConduct = .established
    · cases hC : art267ConversionStatus f <;>
        cases h3 : art267Tier3Status t f <;>
        cases h2 : art267Tier2Status t f <;>
        cases h1 : snatchingLargerEntryCheck.expected t f <;>
        simp [art267Disposition, hS, hC, h3, h2, h1]
    · simp [art267Disposition, hS]

theorem art267PureSnatching_amount_monotonic
    (t : SnatchingRegionalThresholds) (f : Art267Facts) (a₁ a₂ : Nat)
    (hValid : validSnatchingThresholds.expected t = true)
    (hConduct : f.snatchingConduct = .established)
    (hNoConv : art267ConversionStatus f = .negated)
    (hPlot3Det : anySnatchingPlotItems3To10 f.halfEntryPlot ≠ .undetermined)
    (hInjDet : f.causedSeriousInjury ≠ .undetermined)
    (hSuiDet : f.causedSuicide ≠ .undetermined)
    (hDthDet : f.causedDeath ≠ .undetermined)
    (hLe : a₁ ≤ a₂) :
    snatchingDispositionRank (art267Disposition.expected t { f with amountFen := a₁ }) ≤
      snatchingDispositionRank (art267Disposition.expected t { f with amountFen := a₂ }) := by
  let f₁ := { f with amountFen := a₁ }
  let f₂ := { f with amountFen := a₂ }
  have hConv1 : art267ConversionStatus f₁ = .negated := hNoConv
  have hConv2 : art267ConversionStatus f₂ = .negated := hNoConv
  have hOfBoolDet : ∀ b : Bool, FactStatus.ofBool b ≠ .undetermined := by
    intro b; cases b <;> decide
  have hOrDet : ∀ {x y : FactStatus}, x ≠ .undetermined → y ≠ .undetermined →
      x.or y ≠ .undetermined := by
    intro x y hx hy; cases x <;> cases y <;> simp_all [FactStatus.or]
  have hAndDet : ∀ {x y : FactStatus}, x ≠ .undetermined → y ≠ .undetermined →
      x.and y ≠ .undetermined := by
    intro x y hx hy; cases x <;> cases y <;> simp_all [FactStatus.and]
  have hOfBoolMono : ∀ {thr : Nat} {k : Nat},
      FactStatus.ofBool (decide (thr ≤ k * a₁)) = .established →
      FactStatus.ofBool (decide (thr ≤ k * a₂)) = .established := by
    intro thr k h1
    by_cases hA1 : thr ≤ k * a₁
    · have hA2 : thr ≤ k * a₂ := Nat.le_trans hA1 (Nat.mul_le_mul_left k hLe)
      simp [FactStatus.ofBool, hA2]
    · simp [FactStatus.ofBool, hA1] at h1
  have hOfBoolMono1 : ∀ {thr : Nat},
      FactStatus.ofBool (decide (thr ≤ a₁)) = .established →
      FactStatus.ofBool (decide (thr ≤ a₂)) = .established := by
    intro thr h1
    by_cases hA1 : thr ≤ a₁
    · have hA2 : thr ≤ a₂ := Nat.le_trans hA1 hLe
      simp [FactStatus.ofBool, hA2]
    · simp [FactStatus.ofBool, hA1] at h1
  have hT3Det1 : art267Tier3Status t f₁ ≠ .undetermined := by
    dsimp only [art267Tier3Status, snatchingOtherEspeciallySeriousCheck, f₁]
    simp only [hValid, ↓reduceIte]
    exact hOrDet (hOfBoolDet _) (hOrDet hDthDet (hAndDet hPlot3Det (hOfBoolDet _)))
  have hT3Det2 : art267Tier3Status t f₂ ≠ .undetermined := by
    dsimp only [art267Tier3Status, snatchingOtherEspeciallySeriousCheck, f₂]
    simp only [hValid, ↓reduceIte]
    exact hOrDet (hOfBoolDet _) (hOrDet hDthDet (hAndDet hPlot3Det (hOfBoolDet _)))
  have hT2Det1 : art267Tier2Status t f₁ ≠ .undetermined := by
    dsimp only [art267Tier2Status, snatchingOtherSeriousCheck, f₁]
    simp only [hValid, ↓reduceIte]
    exact hOrDet (hOfBoolDet _) (hOrDet hInjDet (hOrDet hSuiDet (hAndDet hPlot3Det (hOfBoolDet _))))
  have hT2Det2 : art267Tier2Status t f₂ ≠ .undetermined := by
    dsimp only [art267Tier2Status, snatchingOtherSeriousCheck, f₂]
    simp only [hValid, ↓reduceIte]
    exact hOrDet (hOfBoolDet _) (hOrDet hInjDet (hOrDet hSuiDet (hAndDet hPlot3Det (hOfBoolDet _))))
  have hT3Mono : art267Tier3Status t f₁ = .established → art267Tier3Status t f₂ = .established := by
    dsimp only [art267Tier3Status, snatchingOtherEspeciallySeriousCheck, f₁, f₂]
    simp only [hValid, ↓reduceIte, or_established_iff, FactStatus.and_eq_established_iff]
    rintro (hFull | hDth | ⟨hP, hHalf⟩)
    · exact Or.inl (hOfBoolMono1 hFull)
    · exact Or.inr (Or.inl hDth)
    · exact Or.inr (Or.inr ⟨hP, hOfBoolMono hHalf⟩)
  have hT2Mono : art267Tier2Status t f₁ = .established → art267Tier2Status t f₂ = .established := by
    dsimp only [art267Tier2Status, snatchingOtherSeriousCheck, f₁, f₂]
    simp only [hValid, ↓reduceIte, or_established_iff, FactStatus.and_eq_established_iff]
    rintro (hFull | hInj | hSui | ⟨hP, hHalf⟩)
    · exact Or.inl (hOfBoolMono1 hFull)
    · exact Or.inr (Or.inl hInj)
    · exact Or.inr (Or.inr (Or.inl hSui))
    · exact Or.inr (Or.inr (Or.inr ⟨hP, hOfBoolMono hHalf⟩))
  have hT1Mono :
      snatchingLargerEntryCheck.expected t f₁ = .established →
      snatchingLargerEntryCheck.expected t f₂ = .established := by
    dsimp only [snatchingLargerEntryCheck, f₁, f₂]
    simp only [hValid, ↓reduceIte, or_established_iff, FactStatus.and_eq_established_iff]
    rintro (hRep | hFull | ⟨hP, hHalf⟩)
    · exact Or.inl hRep
    · exact Or.inr (Or.inl (hOfBoolMono1 hFull))
    · exact Or.inr (Or.inr ⟨hP, hOfBoolMono hHalf⟩)
  change snatchingDispositionRank (art267Disposition.expected t f₁) ≤
    snatchingDispositionRank (art267Disposition.expected t f₂)
  dsimp only [art267Disposition]
  have hC1 : f₁.snatchingConduct = .established := hConduct
  have hC2 : f₂.snatchingConduct = .established := hConduct
  simp only [hC1, hC2, ↓reduceIte, hConv1, hConv2]
  cases h3_1 : art267Tier3Status t f₁ with
  | undetermined => exact False.elim (hT3Det1 h3_1)
  | established =>
    have h3_2 := hT3Mono h3_1
    simp [h3_2, snatchingDispositionRank]
  | negated =>
    cases h3_2 : art267Tier3Status t f₂ with
    | undetermined => exact False.elim (hT3Det2 h3_2)
    | established =>
      cases h2_1 : art267Tier2Status t f₁ with
      | undetermined => exact False.elim (hT2Det1 h2_1)
      | established => simp [snatchingDispositionRank]
      | negated =>
        cases h1_1 : snatchingLargerEntryCheck.expected t f₁ <;> simp [snatchingDispositionRank]
    | negated =>
      cases h2_1 : art267Tier2Status t f₁ with
      | undetermined => exact False.elim (hT2Det1 h2_1)
      | established =>
        have h2_2 := hT2Mono h2_1
        simp [h2_2, snatchingDispositionRank]
      | negated =>
        cases h2_2 : art267Tier2Status t f₂ with
        | undetermined => exact False.elim (hT2Det2 h2_2)
        | established =>
          cases h1_1 : snatchingLargerEntryCheck.expected t f₁ <;> simp [snatchingDispositionRank]
        | negated =>
          cases h1_1 : snatchingLargerEntryCheck.expected t f₁ with
          | established =>
            have h1_2 := hT1Mono h1_1
            simp [h1_2, snatchingDispositionRank]
          | _ =>
            cases h1_2 : snatchingLargerEntryCheck.expected t f₂ <;> simp [snatchingDispositionRank]

/-! ## 四、第268条聚众哄抢罪：首要分子与积极参加者限缩追责及十年封顶必并罚金 -/

/-- 第268条聚众哄抢罪明文限定承担刑事责任的两类主体角色（首要分子、积极参加的；排除一般追随参与者）。 -/
@[legal_model, legal_non_action] inductive MobLootingLiableRole where
  | ringleader
  | activeParticipant
  deriving DecidableEq, Repr

@[legal_model] def mobLootingLiableRoles : LegalModel (List MobLootingLiableRole) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 268 "1"
        "聚众哄抢公私财物，数额较大或者有其他严重情节的，对首要分子和积极参加的，处三年以下有期徒刑、拘役或者管制，并处罚金；数额巨大或者有其他特别严重情节的，处三年以上十年以下有期徒刑，并处罚金。"
     methods := [.literal]
     conclusion := "聚众哄抢罪仅追究首要分子和积极参加者的刑事责任，一般参加哄抢的群众不构成本罪。"
     scopeNote := "未转化为使用暴力、胁迫抢劫的前提下，一般追随参与者由治安管理处罚等行政规范调整。" },
   [.ringleader, .activeParticipant]⟩

@[legal_model] def mobLootingLiableRoleTerms :
    LegalModel.EnumerationMapping mobLootingLiableRoles :=
  { entries := [
      ("首要分子", [.ringleader]),
      ("积极参加的", [.activeParticipant])] }

/-- 两档递进程度事实一致性核验：若低档门槛（较大/严重）被否定而高档门槛（巨大/特别严重）却成立，
视为事实记录自相矛盾，保留 `.undetermined`。 -/
@[legal_model] def progressiveScaleConsistent (reachesBase reachesHigher : FactStatus) :
    FactStatus :=
  if reachesBase = .negated ∧ reachesHigher = .established then .undetermined
  else reachesBase

/-- 第268条聚众哄抢罪案件事实。 -/
@[legal_model] structure Art268Facts where
  gatheredCrowdToLootProperty : FactStatus
  liableRole : MobLootingLiableRole → FactStatus
  amountLargerOrOtherSerious : FactStatus
  amountHugeOrOtherEspeciallySerious : FactStatus

/-- 第268条聚众哄抢罪定罪要件核验。 -/
@[legal_model] def art268Conviction : LegalModel (Art268Facts → FactStatus) :=
  ⟨{ source := mobLootingLiableRoles.reading.source
     methods := [.literal]
     conclusion := "须同时具备聚众哄抢公私财物客观行为、行为人系首要分子或积极参加者身份，以及达到数额较大或者有其他严重情节（且与高档程度记录无逻辑抵触）。"
     scopeNote := "既非首要分子亦非积极参加者的一般参与者，即使哄抢总数额巨大亦返回 `.negated`。"
     externalFacts := ["聚众哄抢公私财物事实、行为人在聚众哄抢中的角色（首要分子/积极参加/一般参加）及数额情节档次。"] },
   fun f =>
     FactStatus.all [
       f.gatheredCrowdToLootProperty,
       (f.liableRole .ringleader).or (f.liableRole .activeParticipant),
       progressiveScaleConsistent
         f.amountLargerOrOtherSerious
         f.amountHugeOrOtherEspeciallySerious]⟩

/-- 第268条聚众哄抢罪量刑档位选择：两档均须并处罚金（无单处罚金选项），且最高档为三至十年有期徒刑（无十年以上或无期徒刑档）。 -/
@[legal_model] def art268Sentencing : LegalModel (Art268Facts → Option SentenceBand) :=
  ⟨{ source := mobLootingLiableRoles.reading.source
     methods := [.literal, .systematic]
     conclusion := "定罪成立且高档情节已查明时，未达数额巨大或其他特别严重情节的处三年以下有期徒刑、拘役或者管制并处罚金；达到的处三年以上十年以下有期徒刑并处罚金。"
     scopeNote := "与第267条第1款不同，第268条第一档不设单处罚金，且全条无十年以上有期徒刑或无期徒刑档。"
     externalFacts := ["第268条入罪事实及是否达到数额巨大或者有其他特别严重情节。"] },
   fun f =>
     if art268Conviction.expected f = .established then
       match f.amountHugeOrOtherEspeciallySerious with
       | .negated => some ⟨.upToThreeYearsControlOrDetention, some .mandatoryConcurrentFine⟩
       | .established => some ⟨.threeToTenYears, some .mandatoryConcurrentFine⟩
       | .undetermined => none
     else none⟩

theorem art268Conviction_iff_and_ordinaryFollower_exclusion (f : Art268Facts) :
    (art268Conviction.expected f = .established ↔
      f.gatheredCrowdToLootProperty = .established ∧
      (f.liableRole .ringleader = .established ∨
       f.liableRole .activeParticipant = .established) ∧
      f.amountLargerOrOtherSerious = .established) ∧
    -- 一般随众参加者（非首要分子、非积极参加）：即使聚众哄抢数额巨大、情节特别严重，亦不构成本罪
    art268Conviction.expected {
      gatheredCrowdToLootProperty := .established
      liableRole := fun _ => .negated
      amountLargerOrOtherSerious := .established
      amountHugeOrOtherEspeciallySerious := .established
    } = .negated ∧
    -- 自相矛盾程度记录（基础门槛否定而高档门槛确证）返回 `.undetermined`（fail-closed）
    art268Conviction.expected {
      gatheredCrowdToLootProperty := .established
      liableRole := fun | .ringleader => .established | _ => .negated
      amountLargerOrOtherSerious := .negated
      amountHugeOrOtherEspeciallySerious := .established
    } = .undetermined ∧
    progressiveScaleConsistent .negated .negated = .negated := by
  refine ⟨?_, rfl, rfl, rfl⟩
  simp only [art268Conviction, FactStatus.all, FactStatus.and_eq_established_iff,
    or_established_iff, and_true]
  constructor
  · rintro ⟨hG, hR, hP⟩
    refine ⟨hG, hR, ?_⟩
    dsimp only [progressiveScaleConsistent] at hP
    split at hP
    · contradiction
    · exact hP
  · rintro ⟨hG, hR, hBase⟩
    refine ⟨hG, hR, ?_⟩
    simp [progressiveScaleConsistent, hBase]

theorem art268Sentencing_iff_and_tenYear_cap (f : Art268Facts) :
    (art268Sentencing.expected f =
      some ⟨.upToThreeYearsControlOrDetention, some .mandatoryConcurrentFine⟩ ↔
      art268Conviction.expected f = .established ∧
      f.amountHugeOrOtherEspeciallySerious = .negated) ∧
    (art268Sentencing.expected f =
      some ⟨.threeToTenYears, some .mandatoryConcurrentFine⟩ ↔
      art268Conviction.expected f = .established ∧
      f.amountHugeOrOtherEspeciallySerious = .established) ∧
    (∀ band, art268Sentencing.expected f = some band →
      band.propertyPenalty = some .mandatoryConcurrentFine ∧
      tierAllowsLifeAndDeath.expected band.custodial = (false, false) ∧
      fixedTermMonthsWithinTier.expected band.custodial 121 = false) ∧
    art268Sentencing.expected {
      gatheredCrowdToLootProperty := .established
      liableRole := fun | .activeParticipant => .established | _ => .negated
      amountLargerOrOtherSerious := .established
      amountHugeOrOtherEspeciallySerious := .undetermined
    } = none := by
  refine ⟨?_, ?_, ?_, rfl⟩
  · by_cases hC : art268Conviction.expected f = .established <;>
      cases hH : f.amountHugeOrOtherEspeciallySerious <;>
      simp [art268Sentencing, hC, hH]
  · by_cases hC : art268Conviction.expected f = .established <;>
      cases hH : f.amountHugeOrOtherEspeciallySerious <;>
      simp [art268Sentencing, hC, hH]
  · intro band hBand
    by_cases hC : art268Conviction.expected f = .established
    · cases hH : f.amountHugeOrOtherEspeciallySerious with
      | negated =>
        simp [art268Sentencing, hC, hH] at hBand
        subst hBand
        decide
      | established =>
        simp [art268Sentencing, hC, hH] at hBand
        subst hBand
        decide
      | undetermined =>
        simp [art268Sentencing, hC, hH] at hBand
    · simp [art268Sentencing, hC] at hBand

/-! ## 五、第269条事后转化型抢劫罪：三类前行为 × 三类目的 × 当场暴力/威胁及法定刑底线跃升 -/

/-- 第269条事后转化型抢劫明文列举的三类先行财产犯罪行为类别（盗窃、诈骗、抢夺）。 -/
@[legal_model, legal_non_action] inductive Art269PredicateKind where
  | theft
  | fraud
  | snatching
  deriving DecidableEq, Repr

@[legal_model] def art269PredicateKinds : LegalModel (List Art269PredicateKind) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 269 "1"
        "犯盗窃、诈骗、抢夺罪，为窝藏赃物、抗拒抓捕或者毁灭罪证而当场使用暴力或者以暴力相威胁的，依照本法第二百六十三条的规定定罪处罚。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 264 "1"
        "盗窃公私财物，数额较大的，或者多次盗窃、入户盗窃、携带凶器盗窃、扒窃的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；数额巨大或者有其他严重情节的，处三年以上十年以下有期徒刑，并处罚金；数额特别巨大或者有其他特别严重情节的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产。",
        .relatedProvision, "第264条盗窃罪先行行为条款。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 266 "1"
        "诈骗公私财物，数额较大的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；数额巨大或者有其他严重情节的，处三年以上十年以下有期徒刑，并处罚金；数额特别巨大或者有其他特别严重情节的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产。本法另有规定的，依照规定。",
        .relatedProvision, "第266条诈骗罪先行行为条款。"⟩,
       ⟨propertyCustodialTiers.reading.source, .relatedProvision, "第267条第1款抢夺罪先行行为条款。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第269条法定先行行为严格限于盗窃、诈骗、抢夺三类，侵占、故意毁坏财物等其他财产犯罪不适用本条事后转化规定。"
     scopeNote := "先行行为是否符合依法转化前提（含入户盗窃、折半入罪抢夺等）由 `predicateQualifiesForConversion` 核定。" },
   [.theft, .fraud, .snatching]⟩

@[legal_model] def art269PredicateKindTerms :
    LegalModel.EnumerationMapping art269PredicateKinds :=
  { entries := [
      ("盗窃", [.theft]),
      ("诈骗", [.fraud]),
      ("抢夺", [.snatching])] }

/-- 第269条明文列举的三类法定主观目的（窝藏赃物、抗拒抓捕、毁灭罪证）。 -/
@[legal_model, legal_non_action] inductive Art269ConversionPurpose where
  | concealBooty
  | resistArrest
  | destroyEvidence
  deriving DecidableEq, Repr

@[legal_model] def art269ConversionPurposes : LegalModel (List Art269ConversionPurpose) :=
  ⟨{ source := art269PredicateKinds.reading.source
     methods := [.literal]
     conclusion := "事后使用暴力或以暴力相威胁须出于窝藏赃物、抗拒抓捕或者毁灭罪证三类法定目的之一。"
     scopeNote := "脱离上述三类目的的事后泄愤报复或另起犯意伤害，不依第269条转化为抢劫罪。" },
   [.concealBooty, .resistArrest, .destroyEvidence]⟩

@[legal_model] def art269ConversionPurposeTerms :
    LegalModel.EnumerationMapping art269ConversionPurposes :=
  { entries := [
      ("窝藏赃物", [.concealBooty]),
      ("抗拒抓捕", [.resistArrest]),
      ("毁灭罪证", [.destroyEvidence])] }

/-- 第269条明文列举的两类当场强制行为（使用暴力、以暴力相威胁）。 -/
@[legal_model, legal_non_action] inductive Art269ForceOrThreat where
  | useViolence
  | threatenWithViolence
  deriving DecidableEq, Repr

@[legal_model] def art269ForceOrThreats : LegalModel (List Art269ForceOrThreat) :=
  ⟨{ source := art269PredicateKinds.reading.source
     methods := [.literal]
     conclusion := "客观强制行为须为当场使用暴力或者以暴力相威胁。"
     scopeNote := "仅作纯粹挣脱逃跑而未使用暴力或以暴力相威胁的，不触发第269条转化。" },
   [.useViolence, .threatenWithViolence]⟩

@[legal_model] def art269ForceOrThreatTerms :
    LegalModel.EnumerationMapping art269ForceOrThreats :=
  { entries := [
      ("使用暴力", [.useViolence]),
      ("以暴力相威胁", [.threatenWithViolence])] }

/-- 第269条事后转化型抢劫输入事实。 -/
@[legal_model] structure Art269Facts where
  predicate : Art269PredicateKind → FactStatus
  predicateQualifiesForConversion : FactStatus
  enteredIsolatedHouseholdForTheft : FactStatus
  purpose : Art269ConversionPurpose → FactStatus
  onTheSpot : FactStatus
  coercion : Art269ForceOrThreat → FactStatus
  otherArt263Aggravation : FactStatus

/-- 第269条事后转化型抢劫成立判定规则。 -/
@[legal_model] def art269Conversion : LegalModel (Art269Facts → FactStatus) :=
  ⟨{ source := art269PredicateKinds.reading.source
     supporting := [
       ⟨fixedTermMonthBounds.reading.source, .relatedProvision, "依照第263条抢劫罪定罪处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2000_35" "最高人民法院关于审理抢劫案件具体应用法律若干问题的解释",
          "2000-11-28", 1, "2"⟩,
        "对于入户盗窃，因被发现而当场使用暴力或者以暴力相威胁的行为，应当认定为入户抢劫。"⟩,
        .authoritativeInterpretation, "入户盗窃被发现当场使用暴力或威胁直接认定为入户抢劫。"⟩]
     methods := [.literal, .systematic]
     conclusion := "须同时满足：（1）实施盗窃、诈骗、抢夺三类法定先行行为之一；（2）先行行为符合转化前提；（3）出于窝藏赃物、抗拒抓捕、毁灭罪证三目的之一；（4）当场实施；（5）使用暴力或者以暴力相威胁。"
     scopeNote := "五项要件缺一不可；脱离当场时空连接或非三类先行行为/三类目的的，按先行行为与后续故意伤害等分别评价。"
     externalFacts := ["先行财产行为类型及转化适格性、主观目的、当场时空连续性、暴力或暴力威胁程度。"] },
   fun f =>
     FactStatus.all [
       anyStatus [f.predicate .theft, f.predicate .fraud, f.predicate .snatching],
       f.predicateQualifiesForConversion,
       anyStatus [f.purpose .concealBooty, f.purpose .resistArrest, f.purpose .destroyEvidence],
       f.onTheSpot,
       (f.coercion .useViolence).or (f.coercion .threatenWithViolence)]⟩

/-- 第269条转化成立后的第263条法定刑幅度路由：
普通事后转化适用第263条基础档（三年以上十年以下有期徒刑，并处罚金）；
若先行行为系入户盗窃（依 `法释〔2000〕35号` 第1条第2款认定为入户抢劫）或具致人重伤、死亡等第263条其他加重情形，
直达第263条加重档（十年以上有期徒刑、无期徒刑或者死刑，并处罚金或者没收财产）。 -/
@[legal_model] def art269ConvertedSentencing :
    LegalModel (Art269Facts → Option SentenceBand) :=
  ⟨{ source := art269PredicateKinds.reading.source
     supporting := [
       ⟨fixedTermMonthBounds.reading.source, .relatedProvision, "第263条基础档与加重档法定刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 263 "1.1" "（一）入户抢劫的；",
        .relatedProvision, "第263条第1项入户抢劫加重条款。"⟩,
       ⟨⟨⟨.pending "fashi_2000_35" "最高人民法院关于审理抢劫案件具体应用法律若干问题的解释",
          "2000-11-28", 1, "2"⟩,
        "对于入户盗窃，因被发现而当场使用暴力或者以暴力相威胁的行为，应当认定为入户抢劫。"⟩,
        .authoritativeInterpretation, "入户盗窃当场转化直接适用入户抢劫加重档。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第269条转化成立即脱离原先行行为第一档三年以下上限及单处罚金可能，跃升至第263条36至120个月有期徒刑并处罚金；入户盗窃当场转化或具其他加重情形的，直达120个月以上有期徒刑、无期徒刑或者死刑。"
     scopeNote := "未成立第269条转化或加重情形未决时返回 `none`。"
     externalFacts := ["第269条转化成立事实、是否系入户盗窃及是否存在致人重伤死亡等其他第263条加重情形。"] },
   fun f =>
     if art269Conversion.expected f = .established then
       let householdTheftAggravated :=
         (f.predicate .theft).and f.enteredIsolatedHouseholdForTheft
       match householdTheftAggravated.or f.otherArt263Aggravation with
       | .established => some ⟨.tenYearsOrMoreLifeOrDeath, some .concurrentFineOrConfiscation⟩
       | .negated => some ⟨.threeToTenYears, some .mandatoryConcurrentFine⟩
       | .undetermined => none
     else none⟩

theorem art269Conversion_iff (f : Art269Facts) :
    art269Conversion.expected f = .established ↔
      (f.predicate .theft = .established ∨
       f.predicate .fraud = .established ∨
       f.predicate .snatching = .established) ∧
      f.predicateQualifiesForConversion = .established ∧
      (f.purpose .concealBooty = .established ∨
       f.purpose .resistArrest = .established ∨
       f.purpose .destroyEvidence = .established) ∧
      f.onTheSpot = .established ∧
      (f.coercion .useViolence = .established ∨
       f.coercion .threatenWithViolence = .established) := by
  simp only [art269Conversion, FactStatus.all, FactStatus.and_eq_established_iff,
    anyStatus, or_established_iff, reduceCtorEq, or_false, and_true]

theorem art269Conversion_nonPredicate_or_offScene_excluded (f : Art269Facts) :
    art269Conversion.expected { f with predicate := fun _ => .negated } = .negated ∧
    art269Conversion.expected { f with predicateQualifiesForConversion := .negated } = .negated ∧
    art269Conversion.expected { f with purpose := fun _ => .negated } = .negated ∧
    art269Conversion.expected { f with onTheSpot := .negated } = .negated ∧
    art269Conversion.expected { f with coercion := fun _ => .negated } = .negated := by
  have hAndNeg : ∀ a : FactStatus, a.and .negated = .negated := fun a => by cases a <;> rfl
  have hNegAnd : ∀ a : FactStatus, FactStatus.and .negated a = .negated := fun _ => rfl
  simp [art269Conversion, anyStatus, FactStatus.or, FactStatus.all, hAndNeg, hNegAnd]

theorem art269ConvertedSentencing_iff (f : Art269Facts) :
    (art269ConvertedSentencing.expected f =
      some ⟨.threeToTenYears, some .mandatoryConcurrentFine⟩ ↔
      art269Conversion.expected f = .established ∧
      ((f.predicate .theft = .negated ∨ f.enteredIsolatedHouseholdForTheft = .negated) ∧
       f.otherArt263Aggravation = .negated)) ∧
    (art269ConvertedSentencing.expected f =
      some ⟨.tenYearsOrMoreLifeOrDeath, some .concurrentFineOrConfiscation⟩ ↔
      art269Conversion.expected f = .established ∧
      ((f.predicate .theft = .established ∧ f.enteredIsolatedHouseholdForTheft = .established) ∨
       f.otherArt263Aggravation = .established)) ∧
    art269ConvertedSentencing.expected {
      predicate := fun | .fraud => .established | _ => .negated
      predicateQualifiesForConversion := .established
      enteredIsolatedHouseholdForTheft := .negated
      purpose := fun | .resistArrest => .established | _ => .negated
      onTheSpot := .established
      coercion := fun | .threatenWithViolence => .established | _ => .negated
      otherArt263Aggravation := .undetermined
    } = none := by
  refine ⟨?_, ?_, rfl⟩
  · by_cases hC : art269Conversion.expected f = .established
    · cases hT : f.predicate .theft <;>
        cases hH : f.enteredIsolatedHouseholdForTheft <;>
        cases hO : f.otherArt263Aggravation <;>
        simp [art269ConvertedSentencing, hC, hT, hH, hO, FactStatus.and, FactStatus.or]
    · simp [art269ConvertedSentencing, hC]
  · by_cases hC : art269Conversion.expected f = .established
    · cases hT : f.predicate .theft <;>
        cases hH : f.enteredIsolatedHouseholdForTheft <;>
        cases hO : f.otherArt263Aggravation <;>
        simp [art269ConvertedSentencing, hC, hT, hH, hO, FactStatus.and, FactStatus.or]
    · simp [art269ConvertedSentencing, hC]

/-- 低于常规“数额较大”起点但依法适格的先行行为（算例一：500元=`50_000`分低于`100_000`分常规起点、但因曾受抢夺行政处罚按50%入罪的抢夺；
算例二：0分未窃得财物即被发现的入户盗窃），在触发第269条事后当场暴力/威胁转化前后的法定刑底线跃升证明：
- 未转化前，500元折半入罪抢夺属第267条第一档（上限36个月、允许单处罚金，35个月合法）；
- 一旦当场抗拒抓捕使用暴力转化为抢劫罪，法定刑立即跃升至第263条36至120个月有期徒刑并处罚金（任何低于36个月的定期刑均不再合法）；
- 零数额入户盗窃被发现当场以暴力相威胁抗拒抓捕的，依第269条及 `法释〔2000〕35号` 第1条第2款直达第263条入户抢劫加重档（120个月以上有期徒刑、无期徒刑或者死刑）。 -/
theorem art269_subThresholdPredicate_jumps_to_art263_floor :
    let tMin : SnatchingRegionalThresholds := ⟨100_000, 3_000_000, 20_000_000⟩
    let subThresholdSnatch : Art267Facts := {
      snatchingConduct := .established
      amountFen := 50_000
      repeatedSnatching := .negated
      halfEntryPlot := fun
        | .item2_priorSnatchingOrLootingAdminPenaltyWithinOneYear => .established
        | _ => .negated
      causedSeriousInjury := .negated
      causedSuicide := .negated
      causedDeath := .negated
      carriedOnPersonStateProhibitedWeapon := .negated
      carriedOtherDangerousInstrument := .negated
      carriedForPurposeOfCrime := .negated
      drivingVehicleToSeizeProperty := .negated
      vehicleRobberyTrigger := fun _ => .negated
      otherArt263AggravationIfConverted := .negated
    }
    let convertedFromSnatch : Art269Facts := {
      predicate := fun | .snatching => .established | _ => .negated
      predicateQualifiesForConversion := art267Conviction.expected tMin subThresholdSnatch
      enteredIsolatedHouseholdForTheft := .negated
      purpose := fun | .resistArrest => .established | _ => .negated
      onTheSpot := .established
      coercion := fun | .useViolence => .established | _ => .negated
      otherArt263Aggravation := .negated
    }
    let convertedZeroFenHouseholdTheft : Art269Facts := {
      predicate := fun | .theft => .established | _ => .negated
      predicateQualifiesForConversion := .established
      enteredIsolatedHouseholdForTheft := .established
      purpose := fun | .resistArrest => .established | _ => .negated
      onTheSpot := .established
      coercion := fun | .threatenWithViolence => .established | _ => .negated
      otherArt263Aggravation := .negated
    }
    subThresholdSnatch.amountFen < tMin.largerFloorFen ∧
    art267Sentencing.expected tMin subThresholdSnatch =
      some ⟨.upToThreeYearsControlOrDetention, some .concurrentOrStandaloneFine⟩ ∧
    fixedTermMonthsWithinTier.expected .upToThreeYearsControlOrDetention 35 = true ∧
    art269ConvertedSentencing.expected convertedFromSnatch =
      some ⟨.threeToTenYears, some .mandatoryConcurrentFine⟩ ∧
    (∀ m : Nat, m < 36 → fixedTermMonthsWithinTier.expected .threeToTenYears m = false) ∧
    art269ConvertedSentencing.expected convertedZeroFenHouseholdTheft =
      some ⟨.tenYearsOrMoreLifeOrDeath, some .concurrentFineOrConfiscation⟩ ∧
    (∀ m : Nat, m < 120 →
      fixedTermMonthsWithinTier.expected .tenYearsOrMoreLifeOrDeath m = false) := by
  refine ⟨by decide, rfl, rfl, rfl, ?_, rfl, ?_⟩
  · intro m hm
    dsimp only [fixedTermMonthsWithinTier, fixedTermMonthBounds]
    rw [decide_eq_false_iff_not]
    omega
  · intro m hm
    dsimp only [fixedTermMonthsWithinTier, fixedTermMonthBounds]
    rw [decide_eq_false_iff_not]
    omega

-- 防止主法源与全部关联支持法源（supporting）的条号及款项路径漂移（任何条号扰动均在编译期立即拦截）。
example :
    ([propertyCustodialTiers.reading.source] ++ propertyCustodialTiers.supporting ++
     [propertyPenaltyModes.reading.source] ++ propertyPenaltyModes.supporting ++
     [fixedTermMonthBounds.reading.source] ++ fixedTermMonthBounds.supporting ++
     [fixedTermMonthsWithinTier.reading.source] ++ fixedTermMonthsWithinTier.supporting ++
     [tierAllowsLifeAndDeath.reading.source] ++ tierAllowsLifeAndDeath.supporting ++
     [robberyMeansList.reading.source] ++ robberyMeansList.supporting ++
     [robberyAggravations.reading.source] ++ robberyAggravations.supporting ++
     [qualifiesHouseholdRobbery.reading.source] ++ qualifiesHouseholdRobbery.supporting ++
     [publicTransportVehicles.reading.source] ++ publicTransportVehicles.supporting ++
     [publicTransportRobberyModes.reading.source] ++ publicTransportRobberyModes.supporting ++
     [qualifiesPublicTransportRobbery.reading.source] ++ qualifiesPublicTransportRobbery.supporting ++
     [qualifiesFinancialInstitutionRobbery.reading.source] ++ qualifiesFinancialInstitutionRobbery.supporting ++
     [qualifiesHugeRobberyAmount.reading.source] ++ qualifiesHugeRobberyAmount.supporting ++
     [firearmDisplayModes.reading.source] ++ firearmDisplayModes.supporting ++
     [qualifiesArmedWithFirearmRobbery.reading.source] ++ qualifiesArmedWithFirearmRobbery.supporting ++
     [art263Conviction.reading.source] ++ art263Conviction.supporting ++
     [art263Sentencing.reading.source] ++ art263Sentencing.supporting ++
     [robberyHomicideScenarios.reading.source] ++ robberyHomicideScenarios.supporting ++
     [robberyHomicideChargeOutcomes.reading.source] ++ robberyHomicideChargeOutcomes.supporting ++
     [classifyRobberyRelatedHomicide.reading.source] ++ classifyRobberyRelatedHomicide.supporting ++
     [art232Sentencing.reading.source] ++ art232Sentencing.supporting ++
     [validSnatchingThresholds.reading.source] ++ validSnatchingThresholds.supporting ++
     [snatchingHalfEntryPlots.reading.source] ++ snatchingHalfEntryPlots.supporting ++
     [armedSnatchingProngs.reading.source] ++ armedSnatchingProngs.supporting ++
     [qualifiesArmedSnatchingConversion.reading.source] ++ qualifiesArmedSnatchingConversion.supporting ++
     [vehicleSnatchRobberyTriggers.reading.source] ++ vehicleSnatchRobberyTriggers.supporting ++
     [qualifiesVehicleRobberyConversion.reading.source] ++ qualifiesVehicleRobberyConversion.supporting ++
     [snatchingLargerEntryCheck.reading.source] ++ snatchingLargerEntryCheck.supporting ++
     [snatchingOtherSeriousCheck.reading.source] ++ snatchingOtherSeriousCheck.supporting ++
     [snatchingOtherEspeciallySeriousCheck.reading.source] ++ snatchingOtherEspeciallySeriousCheck.supporting ++
     [art267Dispositions.reading.source] ++ art267Dispositions.supporting ++
     [art267Conviction.reading.source] ++ art267Conviction.supporting ++
     [art267Disposition.reading.source] ++ art267Disposition.supporting ++
     [art267Sentencing.reading.source] ++ art267Sentencing.supporting ++
     [mobLootingLiableRoles.reading.source] ++ mobLootingLiableRoles.supporting ++
     [art268Conviction.reading.source] ++ art268Conviction.supporting ++
     [art268Sentencing.reading.source] ++ art268Sentencing.supporting ++
     [art269PredicateKinds.reading.source] ++ art269PredicateKinds.supporting ++
     [art269ConversionPurposes.reading.source] ++ art269ConversionPurposes.supporting ++
     [art269ForceOrThreats.reading.source] ++ art269ForceOrThreats.supporting ++
     [art269Conversion.reading.source] ++ art269Conversion.supporting ++
     [art269ConvertedSentencing.reading.source] ++ art269ConvertedSentencing.supporting).map
      (fun s => (s.provision.article, s.provision.paragraph)) =
    [(267, "1"), (263, "1"), (268, "1"), (232, "1"),
     (267, "1"), (263, "1"), (268, "1"),
     (263, "1"), (267, "1"), (268, "1"),
     (263, "1"), (267, "1"),
     (263, "1"), (267, "1"), (232, "1"),
     (263, "1"),
     (263, "1"), (263, "1.1"), (263, "1.2"), (263, "1.3"), (263, "1.4"),
     (263, "1.5"), (263, "1.6"), (263, "1.7"), (263, "1.8"),
     (1, "1"), (1, "2"), (263, "1.1"),
     (2, "1"),
     (2, "1"),
     (2, "1"), (263, "1.2"),
     (3, "1"), (3, "2"), (263, "1.3"),
     (4, "1"), (1, "1"), (263, "1.4"),
     (5, "1"),
     (5, "1"), (263, "1.7"),
     (263, "1"),
     (263, "1"), (263, "1.1"), (263, "1.2"), (263, "1.3"), (263, "1.4"),
     (263, "1.5"), (263, "1.6"), (263, "1.7"), (263, "1.8"),
     (.body, "1"), (.body, "2"),
     (.body, "2"), (.body, "1"),
     (.body, "1"), (.body, "2"), (263, "1"), (263, "1.5"), (232, "1"),
     (232, "1"),
     (1, "1"), (1, "2"), (267, "1"),
     (2, "1"), (2, "1.1"), (2, "1.2"), (2, "1.3"), (2, "1.4"), (2, "1.5"),
     (2, "1.6"), (2, "1.7"), (2, "1.8"), (2, "1.9"), (2, "1.10"),
     (6, "1"),
     (267, "2"), (6, "1"), (263, "1"),
     (6, "1"), (6, "1.1"), (6, "1.2"), (6, "1.3"),
     (6, "1"), (6, "1.1"), (6, "1.2"), (6, "1.3"), (263, "1"), (267, "1"),
     (2, "1"), (2, "1.1"), (2, "1.2"), (2, "1.3"), (2, "1.4"), (2, "1.5"),
     (2, "1.6"), (2, "1.7"), (2, "1.8"), (2, "1.9"), (2, "1.10"), (1, "1"), (267, "1"),
     (3, "1"), (3, "1.1"), (3, "1.2"), (3, "1.3"), (1, "1"), (267, "1"),
     (4, "1"), (4, "1.1"), (4, "1.2"), (1, "1"), (267, "1"),
     (267, "1"), (267, "2"),
     (267, "1"), (267, "2"), (6, "1"), (1, "1"),
     (267, "1"), (267, "2"), (6, "1"), (1, "1"), (2, "1"), (3, "1"), (4, "1"),
     (267, "1"), (267, "2"), (263, "1"),
     (268, "1"),
     (268, "1"),
     (268, "1"),
     (269, "1"), (264, "1"), (266, "1"), (267, "1"),
     (269, "1"),
     (269, "1"),
     (269, "1"), (263, "1"), (1, "2"),
     (269, "1"), (263, "1"), (263, "1.1"), (1, "2")] := by decide

end CnLaw.Semantics.Criminal.GeneralProvisions.RobberyAndSnatching
