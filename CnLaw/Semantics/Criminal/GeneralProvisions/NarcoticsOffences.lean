import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import Init.Data.List.Perm

/-!
# 刑法分则第六章第七节：走私、贩卖、运输、制造毒品罪体系、毫克级多毒种精确折算与毒品再犯核验

本模块对《中华人民共和国刑法》（`cn_08_001`，`2024-03-01` 现行有效版）分则第六章第七节
第三百四十七条（第一款至第七款）、第三百四十八条、第三百四十九条（第一款至第三款）、
第三百五十条（第一款至第三款）、第三百五十一条（第一款至第三款）、第三百五十二条、
第三百五十三条（第一款至第三款）、第三百五十四条、第三百五十五条（第一款至第二款）、
第三百五十六条、第三百五十七条（第一款至第二款）及关联总则第六十五条、第七十四条、第八十一条、第九十九条，
联读《最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释》
（`.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释"`，
`2016-04-11` 施行版，第一条至第十五条全文）建立纯内核形式化语义模型与机器可核验证明：

1. **第347条零起点追责、1毫克对第348条入罪鸿沟与多毒种无截断毫克公分母精确折算**
   （《刑法》第99条、第347条第1—7款、第357条第1—2款 × 《法释〔2016〕8号》第1—4条）：
   以 `3_000_000_000` 为《刑法》第347条3类明列毒品与《解释》第1—2条19档管制毒品“数量大”标准的
   精确最小公倍数公分母单位（`600_000_000` 为“数量较大”起点、`420_000_000` 为 `70%` 接近起点区间），
   实现海洛因/甲基苯丙胺（`50,000` mg / `10,000` mg）至二氢埃托啡（`10` mg / `2` mg）与氯氮卓
   （`500,000,000` mg / `100,000,000` mg）的全谱系零除法、零截断混合百分比累加；证明第347条第1款
   在 `≥ 1` mg 时恒入罪，而 `[1, 9_999]` mg 海洛因单纯持有在第348条下恒不出罪；核验第357条第2款
   非法毒品“不以纯度折算”的字面纯度不变性、《解释》第1条第2款定点药企麻精药品按有效成分折算例外，
   以及“含量极低”掺假混合物的司法鉴定防机械升格守卫。
2. **非法持有毒品、包庇毒犯与窝藏毒赃、制毒物品四阶梯度及非法种植收获前自动铲除时间截断**
   （《刑法》第348、349、350、351、352条 × 《法释〔2016〕8号》第5—10条）：
   证明第347条在一切正数量区间对第348条的量刑严格占优；核验第349条事先通谋转第347条共犯、缉毒人员与
   国家机关工作人员从重处罚、毒赃 `5,000,000` 分（5万元）升档边界及近亲属免罚条件；建立第350条7类制毒物品
   `50% / 1× / 5× / 25×` 四阶克重阶梯、合法生产生活需要出罪与明知他人制毒转制造毒品罪共犯规则；
   证明第351条罂粟与大麻 `1 : 6` 株数/未出苗面积阶梯及第351条第3款“在收获前自动铲除的，可以免除处罚”
   的时间与自愿性双截断充要定理，以及第352条未经灭活种子幼苗入罪门槛。
3. **引诱强迫吸毒、容留吸毒并罚分流、麻精药品从业人员双轨路由与第356条毒品再犯对第65条一般累犯的四象限非对称定理**
   （《刑法》第65、74、81、353、354、355、356条 × 《法释〔2016〕8号》第11—15条）：
   对比第353条引诱教唆欺骗与强迫吸毒量刑支配关系及未成年人一律从重；核验第354条容留吸毒入罪条件、
   贩毒后容留吸毒强制数罪并罚（对比第14条涉毒信息网络择一重罪）及第15条 `20160411` 效力替代边界；
   证明第356条毒品再犯的**前罪严格限缩于5罪**（走私、贩卖、运输、制造、非法持有毒品罪，前罪仅为第354条容留吸毒罪
   不触发第356条）、**后罪覆盖本节全部14罪**（含第354条）、**无5年期限与无有期徒刑门槛**，以及与第65条一般累犯
   竞合时禁止双重重复评价、第74条缓刑与第81条假释法定禁令仅绑定“累犯”而不剥夺纯毒品再犯适用资格的精确结构定理。
-/

namespace CnLaw.Semantics.Criminal.GeneralProvisions.NarcoticsOffences

open CnLaw CnLaw.LawSource CnLaw.LegalModel CnLaw.Organization

/-! ## 1. 法定自由刑与财产刑梯度、毒品目录及毫克级无截断公分母折算体系 -/

/-- 刑法分则第六章第七节毒品犯罪涉及的八档主刑法定幅度（统一以整月表示有期徒刑边界）。 -/
@[legal_model, legal_non_action] inductive NarcoticsCustodialBracket where
  | upToThreeYearsDetentionOrSurveillance
  | upToThreeYearsOrDetention
  | upToFiveYearsDetentionOrSurveillance
  | threeToSevenYearsFixed
  | threeToTenYearsFixed
  | fiveToFifteenYearsFixed
  | sevenToFifteenYearsFixed
  | sevenYearsPlusOrLife
  | fifteenYearsLifeOrDeath
  deriving DecidableEq, Repr

@[legal_model] def narcoticsCustodialBrackets : LegalModel (List NarcoticsCustodialBracket) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 347, "4"⟩, "走私、贩卖、运输、制造鸦片不满二百克、海洛因或者甲基苯丙胺不满十克或者其他少量毒品的，处三年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 355, "1"⟩, "依法从事生产、运输、管理、使用国家管制的麻醉药品、精神药品的人员，违反国家规定，向吸食、注射毒品的人提供国家规定管制的能够使人形成瘾癖的麻醉药品、精神药品的，处三年以下有期徒刑或者拘役，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。向走私、贩卖毒品的犯罪分子或者以牟利为目的，向吸食、注射毒品的人提供国家规定管制的能够使人形成瘾癖的麻醉药品、精神药品的，依照本法第三百四十七条的规定定罪处罚。"⟩, .relatedProvision, "第355条第1款基础档为三年以下有期徒刑或者拘役（不含管制）。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 351, "1"⟩, "非法种植罂粟、大麻等毒品原植物的，一律强制铲除。有下列情形之一的，处五年以下有期徒刑、拘役或者管制，并处罚金："⟩, .relatedProvision, "第351条第1款配置五年以下有期徒刑、拘役或者管制。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 349, "1"⟩, "包庇走私、贩卖、运输、制造毒品的犯罪分子的，为犯罪分子窝藏、转移、隐瞒毒品或者犯罪所得的财物的，处三年以下有期徒刑、拘役或者管制；情节严重的，处三年以上十年以下有期徒刑。"⟩, .relatedProvision, "第349条第1款情节严重配置三年以上十年以下有期徒刑。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 351, "2"⟩, "非法种植罂粟三千株以上或者其他毒品原植物数量大的，处五年以上有期徒刑，并处罚金或者没收财产。"⟩, .relatedProvision, "第351条第2款配置五年以上有期徒刑（单罪上限十五年）。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "3"⟩, "走私、贩卖、运输、制造鸦片二百克以上不满一千克、海洛因或者甲基苯丙胺十克以上不满五十克或者其他毒品数量较大的，处七年以上有期徒刑，并处罚金。"⟩, .relatedProvision, "第347条第3款配置七年以上有期徒刑（单罪上限十五年）。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 348, "1"⟩, "非法持有鸦片一千克以上、海洛因或者甲基苯丙胺五十克以上或者其他毒品数量大的，处七年以上有期徒刑或者无期徒刑，并处罚金；非法持有鸦片二百克以上不满一千克、海洛因或者甲基苯丙胺十克以上不满五十克或者其他毒品数量较大的，处三年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。"⟩, .relatedProvision, "第348条数量大配置七年以上有期徒刑或者无期徒刑。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2"⟩, "走私、贩卖、运输、制造毒品，有下列情形之一的，处十五年有期徒刑、无期徒刑或者死刑，并处没收财产："⟩, .relatedProvision, "第347条第2款配置十五年有期徒刑、无期徒刑或者死刑。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩, "本法所称以上、以下、以内，包括本数。"⟩, .relatedProvision, "第99条界定以上、以下、以内包括本数。"⟩ ]
     conclusion := "第六章第七节毒品犯罪共配置八档法定主刑幅度，相邻有期徒刑档位在36、60、84、180个月处依第99条闭区间衔接。"
     scopeNote := "单罪有期徒刑上限受总则第45条十五年（180个月）约束；无期徒刑与死刑由专门布尔标记区分。" },
   [ .upToThreeYearsDetentionOrSurveillance, .upToThreeYearsOrDetention, .upToFiveYearsDetentionOrSurveillance, .threeToSevenYearsFixed, .threeToTenYearsFixed, .fiveToFifteenYearsFixed, .sevenToFifteenYearsFixed, .sevenYearsPlusOrLife, .fifteenYearsLifeOrDeath ]⟩

@[legal_model] def narcoticsCustodialBracketsMapping :
    LegalModel.EnumerationMapping narcoticsCustodialBrackets where
  entries := [
      ("三年以下有期徒刑、拘役", [.upToThreeYearsDetentionOrSurveillance]),
      ("三年以下有期徒刑或者拘役", [.upToThreeYearsOrDetention]),
      ("五年以下有期徒刑", [.upToFiveYearsDetentionOrSurveillance]),
      ("三年以上七年以下有期徒刑", [.threeToSevenYearsFixed]),
      ("三年以上十年以下有期徒刑", [.threeToTenYearsFixed]),
      ("处五年以上有期徒刑", [.fiveToFifteenYearsFixed]),
      ("处七年以上有期徒刑，", [.sevenToFifteenYearsFixed]),
      ("七年以上有期徒刑或者无期徒刑", [.sevenYearsPlusOrLife]),
      ("十五年有期徒刑、无期徒刑", [.fifteenYearsLifeOrDeath]) ]

private theorem narcoticsCustodialBrackets_anchor :
    narcoticsCustodialBrackets.provision = ⟨.registered "cn_08_001", "2024-03-01", 347, "4"⟩ ∧
    narcoticsCustodialBrackets.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 355, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 351, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 349, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 351, "2"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "3"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 348, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "2"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩ ] ∧
    narcoticsCustodialBrackets.expected = [ .upToThreeYearsDetentionOrSurveillance, .upToThreeYearsOrDetention, .upToFiveYearsDetentionOrSurveillance, .threeToSevenYearsFixed, .threeToTenYearsFixed, .fiveToFifteenYearsFixed, .sevenToFifteenYearsFixed, .sevenYearsPlusOrLife, .fifteenYearsLifeOrDeath ] := ⟨rfl, rfl, rfl⟩

/-- 第六章第七节毒品犯罪配置的附加财产刑模式。 -/
@[legal_model, legal_non_action] inductive NarcoticsPropertyPenalty where
  | noPropertyPenalty
  | concurrentOrStandaloneFine
  | mandatoryFine
  | fineOrConfiscation
  | mandatoryConfiscation
  deriving DecidableEq, Repr

@[legal_model] def narcoticsPropertyPenalties : LegalModel (List NarcoticsPropertyPenalty) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2"⟩, "走私、贩卖、运输、制造毒品，有下列情形之一的，处十五年有期徒刑、无期徒刑或者死刑，并处没收财产："⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "3"⟩, "走私、贩卖、运输、制造鸦片二百克以上不满一千克、海洛因或者甲基苯丙胺十克以上不满五十克或者其他毒品数量较大的，处七年以上有期徒刑，并处罚金。"⟩, .relatedProvision, "第347条第3款并处罚金。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 350, "1"⟩, "违反国家规定，非法生产、买卖、运输醋酸酐、乙醚、三氯甲烷或者其他用于制造毒品的原料、配剂，或者携带上述物品进出境，情节较重的，处三年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金；情节特别严重的，处七年以上有期徒刑，并处罚金或者没收财产。"⟩, .relatedProvision, "第350条第1款情节特别严重并处罚金或者没收财产。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 352, "1"⟩, "非法买卖、运输、携带、持有未经灭活的罂粟等毒品原植物种子或者幼苗，数量较大的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金。"⟩, .relatedProvision, "第352条并处或者单处罚金。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 349, "1"⟩, "包庇走私、贩卖、运输、制造毒品的犯罪分子的，为犯罪分子窝藏、转移、隐瞒毒品或者犯罪所得的财物的，处三年以下有期徒刑、拘役或者管制；情节严重的，处三年以上十年以下有期徒刑。"⟩, .relatedProvision, "第349条第1款未配置附加财产刑。"⟩ ]
     conclusion := "第六章第七节财产刑区分无财产刑、并处或者单处罚金、并处罚金、并处罚金或者没收财产、并处没收财产五种法定模式。"
     scopeNote := "罚金具体数额及没收个人全部或部分财产由审判机关依总则第52条、第59条裁量。" },
   [ .noPropertyPenalty, .concurrentOrStandaloneFine, .mandatoryFine, .fineOrConfiscation, .mandatoryConfiscation ]⟩

@[legal_model] def narcoticsPropertyPenaltiesMapping :
    LegalModel.EnumerationMapping narcoticsPropertyPenalties where
  entries := [
      ("三年以上十年以下有期徒刑。", [.noPropertyPenalty]),
      ("并处或者单处罚金", [.concurrentOrStandaloneFine]),
      ("并处罚金。", [.mandatoryFine]),
      ("并处罚金或者没收财产", [.fineOrConfiscation]),
      ("并处没收财产", [.mandatoryConfiscation]) ]

private theorem narcoticsPropertyPenalties_anchor :
    narcoticsPropertyPenalties.provision = ⟨.registered "cn_08_001", "2024-03-01", 347, "2"⟩ ∧
    narcoticsPropertyPenalties.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 347, "3"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 350, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 352, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 349, "1"⟩ ] ∧
    narcoticsPropertyPenalties.expected = [ .noPropertyPenalty, .concurrentOrStandaloneFine, .mandatoryFine, .fineOrConfiscation, .mandatoryConfiscation ] := ⟨rfl, rfl, rfl⟩

/-- 法定主刑幅度的整月边界与最高刑种描述结构。 -/
@[legal_model] structure CustodialRangeSpec where
  minMonths : Nat
  maxFixedMonths : Nat
  allowsPublicSurveillance : Bool
  allowsLifeImprisonment : Bool
  allowsDeathPenalty : Bool
  deriving DecidableEq, Repr

/-- 按《刑法》第99条“以上、以下、以内，包括本数”展开九档毒品犯罪主刑幅度。 -/
@[legal_model] def custodialBracketSpec : NarcoticsCustodialBracket → CustodialRangeSpec
  | .upToThreeYearsDetentionOrSurveillance => ⟨0, 36, true, false, false⟩
  | .upToThreeYearsOrDetention => ⟨0, 36, false, false, false⟩
  | .upToFiveYearsDetentionOrSurveillance => ⟨0, 60, true, false, false⟩
  | .threeToSevenYearsFixed => ⟨36, 84, false, false, false⟩
  | .threeToTenYearsFixed => ⟨36, 120, false, false, false⟩
  | .fiveToFifteenYearsFixed => ⟨60, 180, false, false, false⟩
  | .sevenToFifteenYearsFixed => ⟨84, 180, false, false, false⟩
  | .sevenYearsPlusOrLife => ⟨84, 180, false, true, false⟩
  | .fifteenYearsLifeOrDeath => ⟨180, 180, false, true, true⟩

/-- 《刑法》第99条联读分则第六章第七节各罪主刑幅度的整月闭区间展开模型。 -/
@[legal_model] def art99NarcoticsCustodialModel : LegalModel (NarcoticsCustodialBracket → CustodialRangeSpec) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 347, "3"⟩, "走私、贩卖、运输、制造鸦片二百克以上不满一千克、海洛因或者甲基苯丙胺十克以上不满五十克或者其他毒品数量较大的，处七年以上有期徒刑，并处罚金。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩, "本法所称以上、以下、以内，包括本数。"⟩, .relatedProvision, "第99条规定以上、以下、以内包括本数。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2"⟩, "走私、贩卖、运输、制造毒品，有下列情形之一的，处十五年有期徒刑、无期徒刑或者死刑，并处没收财产："⟩, .relatedProvision, "第347条第2款十五年有期徒刑、无期徒刑或者死刑。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "4"⟩, "走私、贩卖、运输、制造鸦片不满二百克、海洛因或者甲基苯丙胺不满十克或者其他少量毒品的，处三年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。"⟩, .relatedProvision, "第347条第4款三年以下与三年以上七年以下衔接。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 348, "1"⟩, "非法持有鸦片一千克以上、海洛因或者甲基苯丙胺五十克以上或者其他毒品数量大的，处七年以上有期徒刑或者无期徒刑，并处罚金；非法持有鸦片二百克以上不满一千克、海洛因或者甲基苯丙胺十克以上不满五十克或者其他毒品数量较大的，处三年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。"⟩, .relatedProvision, "第348条七年以上有期徒刑或者无期徒刑。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 349, "1"⟩, "包庇走私、贩卖、运输、制造毒品的犯罪分子的，为犯罪分子窝藏、转移、隐瞒毒品或者犯罪所得的财物的，处三年以下有期徒刑、拘役或者管制；情节严重的，处三年以上十年以下有期徒刑。"⟩, .relatedProvision, "第349条三年以上十年以下有期徒刑。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 351, "1"⟩, "非法种植罂粟、大麻等毒品原植物的，一律强制铲除。有下列情形之一的，处五年以下有期徒刑、拘役或者管制，并处罚金："⟩, .relatedProvision, "第351条五年以下有期徒刑。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 351, "2"⟩, "非法种植罂粟三千株以上或者其他毒品原植物数量大的，处五年以上有期徒刑，并处罚金或者没收财产。"⟩, .relatedProvision, "第351条五年以上有期徒刑。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 355, "1"⟩, "依法从事生产、运输、管理、使用国家管制的麻醉药品、精神药品的人员，违反国家规定，向吸食、注射毒品的人提供国家规定管制的能够使人形成瘾癖的麻醉药品、精神药品的，处三年以下有期徒刑或者拘役，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。向走私、贩卖毒品的犯罪分子或者以牟利为目的，向吸食、注射毒品的人提供国家规定管制的能够使人形成瘾癖的麻醉药品、精神药品的，依照本法第三百四十七条的规定定罪处罚。"⟩, .relatedProvision, "第355条三年以下有期徒刑或者拘役。"⟩ ]
     conclusion := "各档有期徒刑上下限均含本数，并在36、60、84、180个月端点处无缝衔接。"
     scopeNote := "仅刻画分则法定主刑区间与管制、无期徒刑、死刑可用性。" },
   custodialBracketSpec⟩

private theorem art99NarcoticsCustodialModel_anchor :
    art99NarcoticsCustodialModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 347, "3"⟩ ∧
    art99NarcoticsCustodialModel.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "2"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "4"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 348, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 349, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 351, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 351, "2"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 355, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 1（《刑法》第99条毒品犯罪主刑闭区间良定性与36/60/84/180个月无缝衔接定理）：
每一档主刑均满足 `minMonths ≤ maxFixedMonths` 且 `36 ≤ maxFixedMonths`，
且相邻档位在 `36`、`60`、`84`、`180` 个月端点处闭区间精确共享边界；
同时死刑仅在第347条第2款顶格档开启，第348条非法持有顶格档虽含无期徒刑但法定排除死刑。 -/
theorem art99_narcotics_custodial_brackets_contiguous :
    (∀ b : NarcoticsCustodialBracket,
      (art99NarcoticsCustodialModel.expected b).minMonths ≤
        (art99NarcoticsCustodialModel.expected b).maxFixedMonths ∧
      36 ≤ (art99NarcoticsCustodialModel.expected b).maxFixedMonths) ∧
    (art99NarcoticsCustodialModel.expected .upToThreeYearsDetentionOrSurveillance).maxFixedMonths =
      (art99NarcoticsCustodialModel.expected .threeToSevenYearsFixed).minMonths ∧
    (art99NarcoticsCustodialModel.expected .threeToSevenYearsFixed).maxFixedMonths =
      (art99NarcoticsCustodialModel.expected .sevenToFifteenYearsFixed).minMonths ∧
    (art99NarcoticsCustodialModel.expected .sevenToFifteenYearsFixed).maxFixedMonths =
      (art99NarcoticsCustodialModel.expected .fifteenYearsLifeOrDeath).minMonths ∧
    (art99NarcoticsCustodialModel.expected .upToFiveYearsDetentionOrSurveillance).maxFixedMonths =
      (art99NarcoticsCustodialModel.expected .fiveToFifteenYearsFixed).minMonths ∧
    (∀ b : NarcoticsCustodialBracket,
      (art99NarcoticsCustodialModel.expected b).allowsDeathPenalty = true ↔
        b = .fifteenYearsLifeOrDeath) ∧
    (art99NarcoticsCustodialModel.expected .upToThreeYearsOrDetention).allowsPublicSurveillance = false ∧
    (art99NarcoticsCustodialModel.expected .upToThreeYearsDetentionOrSurveillance).allowsPublicSurveillance = true ∧
    (art99NarcoticsCustodialModel.expected .sevenYearsPlusOrLife).allowsLifeImprisonment = true ∧
    (art99NarcoticsCustodialModel.expected .sevenYearsPlusOrLife).allowsDeathPenalty = false ∧
    (art99NarcoticsCustodialModel.expected .threeToTenYearsFixed).maxFixedMonths = 120 := by
  refine ⟨?_, rfl, rfl, rfl, rfl, ?_, rfl, rfl, rfl, rfl, rfl⟩
  · intro b; cases b <;> decide
  · intro b; cases b <;> decide

/-- 《刑法》第347条、第348条直接明列克重阈值的三类基准毒品。 -/
@[legal_model, legal_non_action] inductive StatutoryNarcoticDrug where
  | opium
  | heroin
  | methamphetamine
  deriving DecidableEq, Repr

@[legal_model] def statutoryNarcoticDrugs : LegalModel (List StatutoryNarcoticDrug) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2.1"⟩, "（一）走私、贩卖、运输、制造鸦片一千克以上、海洛因或者甲基苯丙胺五十克以上或者其他毒品数量大的；"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "3"⟩, "走私、贩卖、运输、制造鸦片二百克以上不满一千克、海洛因或者甲基苯丙胺十克以上不满五十克或者其他毒品数量较大的，处七年以上有期徒刑，并处罚金。"⟩, .relatedProvision, "第347条第3款鸦片二百克以上不满一千克、海洛因或者甲基苯丙胺十克以上不满五十克。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 357, "1"⟩, "本法所称的毒品，是指鸦片、海洛因、甲基苯丙胺（冰毒）、吗啡、大麻、可卡因以及国家规定管制的其他能够使人形成瘾癖的麻醉药品和精神药品。"⟩, .relatedProvision, "第357条第1款毒品法定列举定义。"⟩ ]
     conclusion := "刑法分则条文直接规定克重档位的三类基准毒品为鸦片、海洛因与甲基苯丙胺（冰毒）。"
     scopeNote := "其他管制麻醉药品和精神药品的数量标准由《法释〔2016〕8号》第1条、第2条配套规定。" },
   [ .opium, .heroin, .methamphetamine ]⟩

@[legal_model] def statutoryNarcoticDrugsMapping :
    LegalModel.EnumerationMapping statutoryNarcoticDrugs where
  entries := [
      ("鸦片", [.opium]),
      ("海洛因", [.heroin]),
      ("甲基苯丙胺", [.methamphetamine]) ]

private theorem statutoryNarcoticDrugs_anchor :
    statutoryNarcoticDrugs.provision = ⟨.registered "cn_08_001", "2024-03-01", 347, "2.1"⟩ ∧
    statutoryNarcoticDrugs.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 347, "3"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 357, "1"⟩ ] ∧
    statutoryNarcoticDrugs.expected = [ .opium, .heroin, .methamphetamine ] := ⟨rfl, rfl, rfl⟩

/-- 《法释〔2016〕8号》第1条第1款、第2条第1款明列克重或毫克标准的十九类代表性管制毒品。 -/
@[legal_model, legal_non_action] inductive JudicialNarcoticDrug where
  | cocaine
  | mdma
  | morphine
  | fentanyl
  | methcathinone
  | dihydroetorphine
  | pethidine
  | ketamine
  | methadone
  | tramadolOrGhb
  | cannabisOil
  | cannabisResin
  | cannabisLeafOrCigarette
  | codeineOrBuprenorphine
  | triazolamOrMethaqualone
  | alprazolamOrKhat
  | caffeineOrPoppyHusk
  | barbitalGroup
  | diazepamGroup
  deriving DecidableEq, Repr

@[legal_model] def judicialNarcoticDrugs : LegalModel (List JudicialNarcoticDrug) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 1, "1"⟩, "走私、贩卖、运输、制造、非法持有下列毒品，应当认定为刑法第三百四十七条第二款第一项、第三百四十八条规定的“其他毒品数量大”：\n（一）可卡因五十克以上；\n（二）3，4-亚甲二氧基甲基苯丙胺（MDMA）等苯丙胺类毒品（甲基苯丙胺除外）、吗啡一百克以上；\n（三）芬太尼一百二十五克以上；\n（四）甲卡西酮二百克以上；\n（五）二氢埃托啡十毫克以上；\n（六）哌替啶（度冷丁）二百五十克以上；\n（七）氯胺酮五百克以上；\n（八）美沙酮一千克以上；\n（九）曲马多、γ-羟丁酸二千克以上；\n（十）大麻油五千克、大麻脂十千克、大麻叶及大麻烟一百五十千克以上；\n（十一）可待因、丁丙诺啡五千克以上；\n（十二）三唑仑、安眠酮五十千克以上；\n（十三）阿普唑仑、恰特草一百千克以上；\n（十四）咖啡因、罂粟壳二百千克以上；\n（十五）巴比妥、苯巴比妥、安钠咖、尼美西泮二百五十千克以上；\n（十六）氯氮卓、艾司唑仑、地西泮、溴西泮五百千克以上；\n（十七）上述毒品以外的其他毒品数量大的。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 2, "1"⟩, "走私、贩卖、运输、制造、非法持有下列毒品，应当认定为刑法第三百四十七条第三款、第三百四十八条规定的“其他毒品数量较大”：\n（一）可卡因十克以上不满五十克；\n（二）3，4-亚甲二氧基甲基苯丙胺（MDMA）等苯丙胺类毒品（甲基苯丙胺除外）、吗啡二十克以上不满一百克；\n（三）芬太尼二十五克以上不满一百二十五克；\n（四）甲卡西酮四十克以上不满二百克；\n（五）二氢埃托啡二毫克以上不满十毫克；\n（六）哌替啶（度冷丁）五十克以上不满二百五十克；\n（七）氯胺酮一百克以上不满五百克；\n（八）美沙酮二百克以上不满一千克；\n（九）曲马多、γ-羟丁酸四百克以上不满二千克；\n（十）大麻油一千克以上不满五千克、大麻脂二千克以上不满十千克、大麻叶及大麻烟三十千克以上不满一百五十千克；\n（十一）可待因、丁丙诺啡一千克以上不满五千克；\n（十二）三唑仑、安眠酮十千克以上不满五十千克；\n（十三）阿普唑仑、恰特草二十千克以上不满一百千克；\n（十四）咖啡因、罂粟壳四十千克以上不满二百千克；\n（十五）巴比妥、苯巴比妥、安钠咖、尼美西泮五十千克以上不满二百五十千克；\n（十六）氯氮卓、艾司唑仑、地西泮、溴西泮一百千克以上不满五百千克；\n（十七）上述毒品以外的其他毒品数量较大的。"⟩, .relatedProvision, "第2条按第1条标准的五分之一逐项界定其他毒品数量较大。"⟩ ]
     conclusion := "《法释〔2016〕8号》第1—2条在可卡因（50克/10克）至二氢埃托啡（10毫克/2毫克）及氯氮卓等（500千克/100千克）之间确立十九档精确数量阶梯。"
     scopeNote := "同一项内共享相同法定克重阈值的并列品种（如MDMA与吗啡、曲马多与γ-羟丁酸等）按对应档位毫克标准精确适用。" },
   [ .cocaine, .mdma, .morphine, .fentanyl, .methcathinone, .dihydroetorphine, .pethidine, .ketamine, .methadone, .tramadolOrGhb, .cannabisOil, .cannabisResin, .cannabisLeafOrCigarette, .codeineOrBuprenorphine, .triazolamOrMethaqualone, .alprazolamOrKhat, .caffeineOrPoppyHusk, .barbitalGroup, .diazepamGroup ]⟩

@[legal_model] def judicialNarcoticDrugsMapping :
    LegalModel.EnumerationMapping judicialNarcoticDrugs where
  entries := [
      ("可卡因", [.cocaine]),
      ("MDMA", [.mdma]),
      ("吗啡", [.morphine]),
      ("芬太尼", [.fentanyl]),
      ("甲卡西酮", [.methcathinone]),
      ("二氢埃托啡", [.dihydroetorphine]),
      ("哌替啶", [.pethidine]),
      ("氯胺酮", [.ketamine]),
      ("美沙酮", [.methadone]),
      ("曲马多", [.tramadolOrGhb]),
      ("大麻油", [.cannabisOil]),
      ("大麻脂", [.cannabisResin]),
      ("大麻叶及大麻烟", [.cannabisLeafOrCigarette]),
      ("可待因", [.codeineOrBuprenorphine]),
      ("三唑仑", [.triazolamOrMethaqualone]),
      ("阿普唑仑", [.alprazolamOrKhat]),
      ("咖啡因", [.caffeineOrPoppyHusk]),
      ("巴比妥", [.barbitalGroup]),
      ("氯氮卓", [.diazepamGroup]) ]

private theorem judicialNarcoticDrugs_anchor :
    judicialNarcoticDrugs.provision = ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 1, "1"⟩ ∧
    judicialNarcoticDrugs.supporting.map (·.provision) = [
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 2, "1"⟩ ] ∧
    judicialNarcoticDrugs.expected = [ .cocaine, .mdma, .morphine, .fentanyl, .methcathinone, .dihydroetorphine, .pethidine, .ketamine, .methadone, .tramadolOrGhb, .cannabisOil, .cannabisResin, .cannabisLeafOrCigarette, .codeineOrBuprenorphine, .triazolamOrMethaqualone, .alprazolamOrKhat, .caffeineOrPoppyHusk, .barbitalGroup, .diazepamGroup ] := ⟨rfl, rfl, rfl⟩

/-- 全部22类法定与司法解释毒品“数量大”标准的精确最小公倍数公分母单位（`3,000,000,000` 单位 = 100%“数量大” = 50克海洛因当量）。 -/
@[legal_model] def largeQuantityThresholdUnits : Nat := 3_000_000_000

/-- 全部22类毒品“数量较大”起点对应的精确公分母单位（`600,000,000` 单位 = 20%“数量大” = 100%“数量较大” = 10克海洛因当量）。 -/
@[legal_model] def relativelyLargeThresholdUnits : Nat := 600_000_000

/-- 接近“数量较大”起点 `70%`（对应海洛因/甲基苯丙胺 `7` 克 = `7,000` 毫克）的精确公分母单位（`420,000,000` 单位）。 -/
@[legal_model] def nearRelativelyLarge70PctUnits : Nat := 420_000_000

/-- “数量较大”起点 `50%`（《解释》第13条麻精药品入罪线，对应海洛因当量 `5` 克 = `5,000` 毫克）的精确公分母单位（`300,000,000` 单位）。 -/
@[legal_model] def halfRelativelyLarge50PctUnits : Nat := 300_000_000

/-- 《刑法》第347条第3款三类基准毒品“数量较大”最低值（单位：毫克，`1 克 = 1,000 毫克`）。 -/
@[legal_model] def statutoryRelativelyLargeMg : StatutoryNarcoticDrug → Nat
  | .opium => 200_000
  | .heroin => 10_000
  | .methamphetamine => 10_000

/-- 《刑法》第347条第2款第1项三类基准毒品“数量大”最低值（单位：毫克）。 -/
@[legal_model] def statutoryLargeMg : StatutoryNarcoticDrug → Nat
  | .opium => 1_000_000
  | .heroin => 50_000
  | .methamphetamine => 50_000

/-- 三类基准毒品每1毫克对应的精确公分母折算权重（使得 `weight * largeMg = 3,000,000,000`）。 -/
@[legal_model] def statutoryUnitWeightPerMg : StatutoryNarcoticDrug → Nat
  | .opium => 3_000
  | .heroin => 60_000
  | .methamphetamine => 60_000

/-- 《法释〔2016〕8号》第2条十九类管制毒品“数量较大”最低值（单位：毫克）。 -/
@[legal_model] def judicialRelativelyLargeMg : JudicialNarcoticDrug → Nat
  | .cocaine => 10_000
  | .mdma => 20_000
  | .morphine => 20_000
  | .fentanyl => 25_000
  | .methcathinone => 40_000
  | .dihydroetorphine => 2
  | .pethidine => 50_000
  | .ketamine => 100_000
  | .methadone => 200_000
  | .tramadolOrGhb => 400_000
  | .cannabisOil => 1_000_000
  | .cannabisResin => 2_000_000
  | .cannabisLeafOrCigarette => 30_000_000
  | .codeineOrBuprenorphine => 1_000_000
  | .triazolamOrMethaqualone => 10_000_000
  | .alprazolamOrKhat => 20_000_000
  | .caffeineOrPoppyHusk => 40_000_000
  | .barbitalGroup => 50_000_000
  | .diazepamGroup => 100_000_000

/-- 《法释〔2016〕8号》第1条第1款十九类管制毒品“数量大”最低值（单位：毫克）。 -/
@[legal_model] def judicialLargeMg : JudicialNarcoticDrug → Nat
  | .cocaine => 50_000
  | .mdma => 100_000
  | .morphine => 100_000
  | .fentanyl => 125_000
  | .methcathinone => 200_000
  | .dihydroetorphine => 10
  | .pethidine => 250_000
  | .ketamine => 500_000
  | .methadone => 1_000_000
  | .tramadolOrGhb => 2_000_000
  | .cannabisOil => 5_000_000
  | .cannabisResin => 10_000_000
  | .cannabisLeafOrCigarette => 150_000_000
  | .codeineOrBuprenorphine => 5_000_000
  | .triazolamOrMethaqualone => 50_000_000
  | .alprazolamOrKhat => 100_000_000
  | .caffeineOrPoppyHusk => 200_000_000
  | .barbitalGroup => 250_000_000
  | .diazepamGroup => 500_000_000

/-- 十九类司法解释管制毒品每1毫克对应的精确公分母折算权重（零除法、零舍入误差）。 -/
@[legal_model] def judicialUnitWeightPerMg : JudicialNarcoticDrug → Nat
  | .cocaine => 60_000
  | .mdma => 30_000
  | .morphine => 30_000
  | .fentanyl => 24_000
  | .methcathinone => 15_000
  | .dihydroetorphine => 300_000_000
  | .pethidine => 12_000
  | .ketamine => 6_000
  | .methadone => 3_000
  | .tramadolOrGhb => 1_500
  | .cannabisOil => 600
  | .cannabisResin => 300
  | .cannabisLeafOrCigarette => 20
  | .codeineOrBuprenorphine => 600
  | .triazolamOrMethaqualone => 60
  | .alprazolamOrKhat => 30
  | .caffeineOrPoppyHusk => 15
  | .barbitalGroup => 12
  | .diazepamGroup => 6

/-- 单笔刑法明列基准毒品涉案批次（含毫克数及是否属第347条第7款“未经处理”应累计批次）。 -/
@[legal_model] structure StatutoryDrugBatch where
  drug : StatutoryNarcoticDrug
  milligrams : Nat
  unhandledEpisode : Bool
  deriving DecidableEq, Repr

/-- 单笔司法解释明列管制毒品涉案批次（含毫克数及是否属第347条第7款“未经处理”应累计批次）。 -/
@[legal_model] structure JudicialDrugBatch where
  drug : JudicialNarcoticDrug
  milligrams : Nat
  unhandledEpisode : Bool
  deriving DecidableEq, Repr

/-- 多毒种、多批次涉案毒品组合清单。 -/
@[legal_model] structure MultiDrugPortfolio where
  statutoryBatches : List StatutoryDrugBatch
  judicialBatches : List JudicialDrugBatch
  deriving DecidableEq, Repr

/-- 单笔基准毒品批次折算公分母单位（已处理过批次按第347条第7款不重复累计）。 -/
@[legal_model] def statutoryBatchUnits (b : StatutoryDrugBatch) : Nat :=
  if b.unhandledEpisode then statutoryUnitWeightPerMg b.drug * b.milligrams else 0

/-- 单笔司法解释毒品批次折算公分母单位（已处理过批次不重复累计）。 -/
@[legal_model] def judicialBatchUnits (b : JudicialDrugBatch) : Nat :=
  if b.unhandledEpisode then judicialUnitWeightPerMg b.drug * b.milligrams else 0

/-- 基准毒品批次列表总折算单位。 -/
@[legal_model] def sumStatutoryUnits : List StatutoryDrugBatch → Nat
  | [] => 0
  | b :: bs => statutoryBatchUnits b + sumStatutoryUnits bs

/-- 司法解释毒品批次列表总折算单位。 -/
@[legal_model] def sumJudicialUnits : List JudicialDrugBatch → Nat
  | [] => 0
  | b :: bs => judicialBatchUnits b + sumJudicialUnits bs

/-- 多毒种混合涉案清单的未经处理累计公分母总单位。 -/
@[legal_model] def portfolioEquivalentUnits (p : MultiDrugPortfolio) : Nat :=
  sumStatutoryUnits p.statutoryBatches + sumJudicialUnits p.judicialBatches

/-- 《刑法》第347条第2款第1项与第3款三类基准毒品“数量较大”与“数量大”法定毫克阈值表模型。 -/
@[legal_model] def statutoryDrugThresholdsMgModel : LegalModel (StatutoryNarcoticDrug → Nat × Nat) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2.1"⟩, "（一）走私、贩卖、运输、制造鸦片一千克以上、海洛因或者甲基苯丙胺五十克以上或者其他毒品数量大的；"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "3"⟩, "走私、贩卖、运输、制造鸦片二百克以上不满一千克、海洛因或者甲基苯丙胺十克以上不满五十克或者其他毒品数量较大的，处七年以上有期徒刑，并处罚金。"⟩, .relatedProvision, "第347条第3款鸦片200克、海洛因或者甲基苯丙胺10克数量较大标准。"⟩ ]
     conclusion := "鸦片数量较大与数量大阈值分别为200,000毫克与1,000,000毫克，海洛因与甲基苯丙胺分别为10,000毫克与50,000毫克。"
     scopeNote := "1克精确等于1,000毫克。" },
   fun d => (statutoryRelativelyLargeMg d, statutoryLargeMg d)⟩

private theorem statutoryDrugThresholdsMgModel_anchor :
    statutoryDrugThresholdsMgModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 347, "2.1"⟩ ∧
    statutoryDrugThresholdsMgModel.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 347, "3"⟩ ] := ⟨rfl, rfl⟩

/-- 《法释〔2016〕8号》第1条第1款与第2条第1款十九类管制毒品“数量较大”与“数量大”毫克阈值表模型。 -/
@[legal_model] def judicialDrugThresholdsMgModel : LegalModel (JudicialNarcoticDrug → Nat × Nat) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 2, "1"⟩, "走私、贩卖、运输、制造、非法持有下列毒品，应当认定为刑法第三百四十七条第三款、第三百四十八条规定的“其他毒品数量较大”：\n（一）可卡因十克以上不满五十克；\n（二）3，4-亚甲二氧基甲基苯丙胺（MDMA）等苯丙胺类毒品（甲基苯丙胺除外）、吗啡二十克以上不满一百克；\n（三）芬太尼二十五克以上不满一百二十五克；\n（四）甲卡西酮四十克以上不满二百克；\n（五）二氢埃托啡二毫克以上不满十毫克；\n（六）哌替啶（度冷丁）五十克以上不满二百五十克；\n（七）氯胺酮一百克以上不满五百克；\n（八）美沙酮二百克以上不满一千克；\n（九）曲马多、γ-羟丁酸四百克以上不满二千克；\n（十）大麻油一千克以上不满五千克、大麻脂二千克以上不满十千克、大麻叶及大麻烟三十千克以上不满一百五十千克；\n（十一）可待因、丁丙诺啡一千克以上不满五千克；\n（十二）三唑仑、安眠酮十千克以上不满五十千克；\n（十三）阿普唑仑、恰特草二十千克以上不满一百千克；\n（十四）咖啡因、罂粟壳四十千克以上不满二百千克；\n（十五）巴比妥、苯巴比妥、安钠咖、尼美西泮五十千克以上不满二百五十千克；\n（十六）氯氮卓、艾司唑仑、地西泮、溴西泮一百千克以上不满五百千克；\n（十七）上述毒品以外的其他毒品数量较大的。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 1, "1"⟩, "走私、贩卖、运输、制造、非法持有下列毒品，应当认定为刑法第三百四十七条第二款第一项、第三百四十八条规定的“其他毒品数量大”：\n（一）可卡因五十克以上；\n（二）3，4-亚甲二氧基甲基苯丙胺（MDMA）等苯丙胺类毒品（甲基苯丙胺除外）、吗啡一百克以上；\n（三）芬太尼一百二十五克以上；\n（四）甲卡西酮二百克以上；\n（五）二氢埃托啡十毫克以上；\n（六）哌替啶（度冷丁）二百五十克以上；\n（七）氯胺酮五百克以上；\n（八）美沙酮一千克以上；\n（九）曲马多、γ-羟丁酸二千克以上；\n（十）大麻油五千克、大麻脂十千克、大麻叶及大麻烟一百五十千克以上；\n（十一）可待因、丁丙诺啡五千克以上；\n（十二）三唑仑、安眠酮五十千克以上；\n（十三）阿普唑仑、恰特草一百千克以上；\n（十四）咖啡因、罂粟壳二百千克以上；\n（十五）巴比妥、苯巴比妥、安钠咖、尼美西泮二百五十千克以上；\n（十六）氯氮卓、艾司唑仑、地西泮、溴西泮五百千克以上；\n（十七）上述毒品以外的其他毒品数量大的。"⟩, .relatedProvision, "第1条第1款十九类管制毒品数量大毫克/克重标准。"⟩ ]
     conclusion := "十九类司法解释管制毒品的数量较大与数量大毫克阈值严格呈1:5比例。"
     scopeNote := "自二氢埃托啡2毫克/10毫克至氯氮卓100千克/500千克统一按毫克表达。" },
   fun d => (judicialRelativelyLargeMg d, judicialLargeMg d)⟩

private theorem judicialDrugThresholdsMgModel_anchor :
    judicialDrugThresholdsMgModel.provision = ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 2, "1"⟩ ∧
    judicialDrugThresholdsMgModel.supporting.map (·.provision) = [
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 1, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 《刑法》第347条第7款联读《法释〔2016〕8号》第1—2条的多毒种未经处理批次精确毫克公分母累计模型。 -/
@[legal_model] def multiDrugPortfolioUnitsModel : LegalModel (MultiDrugPortfolio → Nat) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 347, "7"⟩, "对多次走私、贩卖、运输、制造毒品，未经处理的，毒品数量累计计算。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2.1"⟩, "（一）走私、贩卖、运输、制造鸦片一千克以上、海洛因或者甲基苯丙胺五十克以上或者其他毒品数量大的；"⟩, .relatedProvision, "第347条第2款第1项鸦片1千克、海洛因或甲基苯丙胺50克数量大标准。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "3"⟩, "走私、贩卖、运输、制造鸦片二百克以上不满一千克、海洛因或者甲基苯丙胺十克以上不满五十克或者其他毒品数量较大的，处七年以上有期徒刑，并处罚金。"⟩, .relatedProvision, "第347条第3款鸦片200克、海洛因或甲基苯丙胺10克数量较大标准。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 1, "1"⟩, "走私、贩卖、运输、制造、非法持有下列毒品，应当认定为刑法第三百四十七条第二款第一项、第三百四十八条规定的“其他毒品数量大”：\n（一）可卡因五十克以上；\n（二）3，4-亚甲二氧基甲基苯丙胺（MDMA）等苯丙胺类毒品（甲基苯丙胺除外）、吗啡一百克以上；\n（三）芬太尼一百二十五克以上；\n（四）甲卡西酮二百克以上；\n（五）二氢埃托啡十毫克以上；\n（六）哌替啶（度冷丁）二百五十克以上；\n（七）氯胺酮五百克以上；\n（八）美沙酮一千克以上；\n（九）曲马多、γ-羟丁酸二千克以上；\n（十）大麻油五千克、大麻脂十千克、大麻叶及大麻烟一百五十千克以上；\n（十一）可待因、丁丙诺啡五千克以上；\n（十二）三唑仑、安眠酮五十千克以上；\n（十三）阿普唑仑、恰特草一百千克以上；\n（十四）咖啡因、罂粟壳二百千克以上；\n（十五）巴比妥、苯巴比妥、安钠咖、尼美西泮二百五十千克以上；\n（十六）氯氮卓、艾司唑仑、地西泮、溴西泮五百千克以上；\n（十七）上述毒品以外的其他毒品数量大的。"⟩, .relatedProvision, "《法释〔2016〕8号》第1条第1款其他毒品数量大毫克/克重标准。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 2, "1"⟩, "走私、贩卖、运输、制造、非法持有下列毒品，应当认定为刑法第三百四十七条第三款、第三百四十八条规定的“其他毒品数量较大”：\n（一）可卡因十克以上不满五十克；\n（二）3，4-亚甲二氧基甲基苯丙胺（MDMA）等苯丙胺类毒品（甲基苯丙胺除外）、吗啡二十克以上不满一百克；\n（三）芬太尼二十五克以上不满一百二十五克；\n（四）甲卡西酮四十克以上不满二百克；\n（五）二氢埃托啡二毫克以上不满十毫克；\n（六）哌替啶（度冷丁）五十克以上不满二百五十克；\n（七）氯胺酮一百克以上不满五百克；\n（八）美沙酮二百克以上不满一千克；\n（九）曲马多、γ-羟丁酸四百克以上不满二千克；\n（十）大麻油一千克以上不满五千克、大麻脂二千克以上不满十千克、大麻叶及大麻烟三十千克以上不满一百五十千克；\n（十一）可待因、丁丙诺啡一千克以上不满五千克；\n（十二）三唑仑、安眠酮十千克以上不满五十千克；\n（十三）阿普唑仑、恰特草二十千克以上不满一百千克；\n（十四）咖啡因、罂粟壳四十千克以上不满二百千克；\n（十五）巴比妥、苯巴比妥、安钠咖、尼美西泮五十千克以上不满二百五十千克；\n（十六）氯氮卓、艾司唑仑、地西泮、溴西泮一百千克以上不满五百千克；\n（十七）上述毒品以外的其他毒品数量较大的。"⟩, .relatedProvision, "《法释〔2016〕8号》第2条第1款其他毒品数量较大毫克/克重标准。"⟩ ]
     conclusion := "对多次未经处理的涉案毒品按各毒种法定阈值折算为3,000,000,000公分母整数单位精确累加，不发生除法截断且排除已处理批次。"
     scopeNote := "定点药企标准规格麻精药品及含量极低掺假异常由第357条纯度与鉴定模型先行核定有效毫克数。" },
   portfolioEquivalentUnits⟩

private theorem multiDrugPortfolioUnitsModel_anchor :
    multiDrugPortfolioUnitsModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 347, "7"⟩ ∧
    multiDrugPortfolioUnitsModel.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 347, "2.1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "3"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 1, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 2, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 2（全部22类法定与司法解释毒品五倍阈值恒等式及无截断公分母精确分解定理）：
1. 《刑法》第347条3类基准毒品与《法释〔2016〕8号》第1—2条19类管制毒品全部严格满足
   `largeMg = 5 * relativelyLargeMg`（五倍比例律）；
2. 每一毒种的整数毫克权重均精确满足 `weight * largeMg = 3_000_000_000` 且
   `weight * relativelyLargeMg = 600_000_000`（零余数、零截断），且二氢埃托啡与海洛因单位毫克效价权重比恰为 `5,000 : 1`。 -/
theorem fivefold_statutory_and_judicial_drug_schedule_invariant :
    (∀ sd : StatutoryNarcoticDrug,
      statutoryLargeMg sd = 5 * statutoryRelativelyLargeMg sd ∧
      1 ≤ statutoryUnitWeightPerMg sd ∧
      statutoryUnitWeightPerMg sd * statutoryLargeMg sd = largeQuantityThresholdUnits ∧
      statutoryUnitWeightPerMg sd * statutoryRelativelyLargeMg sd = relativelyLargeThresholdUnits) ∧
    (∀ jd : JudicialNarcoticDrug,
      judicialLargeMg jd = 5 * judicialRelativelyLargeMg jd ∧
      1 ≤ judicialUnitWeightPerMg jd ∧
      judicialUnitWeightPerMg jd * judicialLargeMg jd = largeQuantityThresholdUnits ∧
      judicialUnitWeightPerMg jd * judicialRelativelyLargeMg jd = relativelyLargeThresholdUnits) ∧
    judicialUnitWeightPerMg .dihydroetorphine = 5_000 * statutoryUnitWeightPerMg .heroin ∧
    largeQuantityThresholdUnits = 5 * relativelyLargeThresholdUnits ∧
    nearRelativelyLarge70PctUnits * 10 = relativelyLargeThresholdUnits * 7 ∧
    halfRelativelyLarge50PctUnits * 2 = relativelyLargeThresholdUnits := by
  refine ⟨?_, ?_, by decide, by decide, by decide, by decide⟩
  · intro sd; cases sd <;> decide
  · intro jd; cases jd <;> decide

/-- 定理 3（单一毒种毫克数与公分母档位双射等价及 `±1` 毫克临界点定理）：
对任意基准毒品 `sd`、任意司法解释毒品 `jd` 及任意毫克数 `mg`：
单笔未经处理批次折算单位达到 `3_000_000_000`（数量大）当且仅当 `mg ≥ largeMg`，
达到 `600_000_000`（数量较大）当且仅当 `mg ≥ relativelyLargeMg`，
达到正单位（`≥ 1`）当且仅当 `mg ≥ 1`；并精确核验海洛因 `9,999 / 10,000` mg、`49,999 / 50,000` mg
与二氢埃托啡 `1 / 2` mg、`9 / 10` mg 的紧邻边界。 -/
theorem single_drug_unit_conversion_exact_iff
    (sd : StatutoryNarcoticDrug) (jd : JudicialNarcoticDrug) (mg : Nat) :
    (largeQuantityThresholdUnits ≤
        multiDrugPortfolioUnitsModel.expected ⟨[⟨sd, mg, true⟩], []⟩ ↔
      statutoryLargeMg sd ≤ mg) ∧
    (relativelyLargeThresholdUnits ≤
        multiDrugPortfolioUnitsModel.expected ⟨[⟨sd, mg, true⟩], []⟩ ↔
      statutoryRelativelyLargeMg sd ≤ mg) ∧
    (1 ≤ multiDrugPortfolioUnitsModel.expected ⟨[⟨sd, mg, true⟩], []⟩ ↔ 1 ≤ mg) ∧
    (largeQuantityThresholdUnits ≤
        multiDrugPortfolioUnitsModel.expected ⟨[], [⟨jd, mg, true⟩]⟩ ↔
      judicialLargeMg jd ≤ mg) ∧
    (relativelyLargeThresholdUnits ≤
        multiDrugPortfolioUnitsModel.expected ⟨[], [⟨jd, mg, true⟩]⟩ ↔
      judicialRelativelyLargeMg jd ≤ mg) ∧
    (1 ≤ multiDrugPortfolioUnitsModel.expected ⟨[], [⟨jd, mg, true⟩]⟩ ↔ 1 ≤ mg) ∧
    multiDrugPortfolioUnitsModel.expected ⟨[⟨.heroin, 9_999, true⟩], []⟩ < relativelyLargeThresholdUnits ∧
    relativelyLargeThresholdUnits ≤ multiDrugPortfolioUnitsModel.expected ⟨[⟨.heroin, 10_000, true⟩], []⟩ ∧
    multiDrugPortfolioUnitsModel.expected ⟨[⟨.heroin, 49_999, true⟩], []⟩ < largeQuantityThresholdUnits ∧
    largeQuantityThresholdUnits ≤ multiDrugPortfolioUnitsModel.expected ⟨[⟨.heroin, 50_000, true⟩], []⟩ ∧
    multiDrugPortfolioUnitsModel.expected ⟨[], [⟨.dihydroetorphine, 1, true⟩]⟩ < relativelyLargeThresholdUnits ∧
    relativelyLargeThresholdUnits ≤ multiDrugPortfolioUnitsModel.expected ⟨[], [⟨.dihydroetorphine, 2, true⟩]⟩ ∧
    multiDrugPortfolioUnitsModel.expected ⟨[], [⟨.dihydroetorphine, 9, true⟩]⟩ < largeQuantityThresholdUnits ∧
    largeQuantityThresholdUnits ≤ multiDrugPortfolioUnitsModel.expected ⟨[], [⟨.dihydroetorphine, 10, true⟩]⟩ := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩
  · cases sd <;> simp [multiDrugPortfolioUnitsModel, portfolioEquivalentUnits, sumStatutoryUnits,
      sumJudicialUnits, statutoryBatchUnits, statutoryUnitWeightPerMg, statutoryLargeMg,
      largeQuantityThresholdUnits] <;> omega
  · cases sd <;> simp [multiDrugPortfolioUnitsModel, portfolioEquivalentUnits, sumStatutoryUnits,
      sumJudicialUnits, statutoryBatchUnits, statutoryUnitWeightPerMg, statutoryRelativelyLargeMg,
      relativelyLargeThresholdUnits] <;> omega
  · cases sd <;> simp [multiDrugPortfolioUnitsModel, portfolioEquivalentUnits, sumStatutoryUnits,
      sumJudicialUnits, statutoryBatchUnits, statutoryUnitWeightPerMg] <;> omega
  · cases jd <;> simp [multiDrugPortfolioUnitsModel, portfolioEquivalentUnits, sumStatutoryUnits,
      sumJudicialUnits, judicialBatchUnits, judicialUnitWeightPerMg, judicialLargeMg,
      largeQuantityThresholdUnits] <;> omega
  · cases jd <;> simp [multiDrugPortfolioUnitsModel, portfolioEquivalentUnits, sumStatutoryUnits,
      sumJudicialUnits, judicialBatchUnits, judicialUnitWeightPerMg, judicialRelativelyLargeMg,
      relativelyLargeThresholdUnits] <;> omega
  · cases jd <;> simp [multiDrugPortfolioUnitsModel, portfolioEquivalentUnits, sumStatutoryUnits,
      sumJudicialUnits, judicialBatchUnits, judicialUnitWeightPerMg] <;> omega

private theorem sumStatutoryUnits_append (xs ys : List StatutoryDrugBatch) :
    sumStatutoryUnits (xs ++ ys) = sumStatutoryUnits xs + sumStatutoryUnits ys := by
  induction xs with
  | nil => simp [sumStatutoryUnits]
  | cons x rest ih => simp [sumStatutoryUnits, ih, Nat.add_assoc]

private theorem sumJudicialUnits_append (xs ys : List JudicialDrugBatch) :
    sumJudicialUnits (xs ++ ys) = sumJudicialUnits xs + sumJudicialUnits ys := by
  induction xs with
  | nil => simp [sumJudicialUnits]
  | cons x rest ih => simp [sumJudicialUnits, ih, Nat.add_assoc]

private theorem sumStatutoryUnits_perm {xs ys : List StatutoryDrugBatch} (h : xs.Perm ys) :
    sumStatutoryUnits xs = sumStatutoryUnits ys := by
  induction h with
  | nil => rfl
  | cons x _ ih => simp [sumStatutoryUnits, ih]
  | swap x y rest => simp [sumStatutoryUnits, Nat.add_left_comm]
  | trans _ _ ih1 ih2 => exact Eq.trans ih1 ih2

private theorem sumJudicialUnits_perm {xs ys : List JudicialDrugBatch} (h : xs.Perm ys) :
    sumJudicialUnits xs = sumJudicialUnits ys := by
  induction h with
  | nil => rfl
  | cons x _ ih => simp [sumJudicialUnits, ih]
  | swap x y rest => simp [sumJudicialUnits, Nat.add_left_comm]
  | trans _ _ ih1 ih2 => exact Eq.trans ih1 ih2

/-- 定理 4（第347条第7款多毒种累计加性、已处理批次零贡献、录入置换不变性与跨毒种50%+50%精确合算定理）：
1. 两份涉案清单合并后的累计单位精确等于各自累计单位之和；
2. 任何 `unhandledEpisode = false`（已受过处理）的批次贡献恒为 `0`，绝不重复计入；
3. 基准毒品列表与司法解释毒品列表在任意排列置换（`List.Perm`）下总折算单位严格不变；
4. 跨毒种百分比相加无截断：`25,000` mg 海洛因（50%）+ `250,000` mg 氯胺酮（50%）精确等于 `3,000,000,000`（达“数量大”），
   而 `24,999` mg 海洛因 + `250,000` mg 氯胺酮为 `2,999,940,000`（严格低于“数量大”）。 -/
theorem multi_drug_portfolio_additivity_and_perm_invariance
    (s₁ s₂ s₁' : List StatutoryDrugBatch)
    (j₁ j₂ j₁' : List JudicialDrugBatch)
    (sd : StatutoryNarcoticDrug) (jd : JudicialNarcoticDrug) (mg : Nat)
    (hs : s₁.Perm s₁') (hj : j₁.Perm j₁') :
    multiDrugPortfolioUnitsModel.expected ⟨s₁ ++ s₂, j₁ ++ j₂⟩ =
      multiDrugPortfolioUnitsModel.expected ⟨s₁, j₁⟩ +
        multiDrugPortfolioUnitsModel.expected ⟨s₂, j₂⟩ ∧
    multiDrugPortfolioUnitsModel.expected ⟨⟨sd, mg, false⟩ :: s₁, ⟨jd, mg, false⟩ :: j₁⟩ =
      multiDrugPortfolioUnitsModel.expected ⟨s₁, j₁⟩ ∧
    multiDrugPortfolioUnitsModel.expected ⟨s₁, j₁⟩ =
      multiDrugPortfolioUnitsModel.expected ⟨s₁', j₁'⟩ ∧
    multiDrugPortfolioUnitsModel.expected
      ⟨[⟨.heroin, 25_000, true⟩], [⟨.ketamine, 250_000, true⟩]⟩ = largeQuantityThresholdUnits ∧
    multiDrugPortfolioUnitsModel.expected
      ⟨[⟨.heroin, 24_999, true⟩], [⟨.ketamine, 250_000, true⟩]⟩ < largeQuantityThresholdUnits := by
  refine ⟨?_, ?_, ?_, by decide, by decide⟩
  · simp [multiDrugPortfolioUnitsModel, portfolioEquivalentUnits,
      sumStatutoryUnits_append, sumJudicialUnits_append]
    omega
  · simp [multiDrugPortfolioUnitsModel, portfolioEquivalentUnits,
      sumStatutoryUnits, sumJudicialUnits, statutoryBatchUnits, judicialBatchUnits]
  · simp [multiDrugPortfolioUnitsModel, portfolioEquivalentUnits,
      sumStatutoryUnits_perm hs, sumJudicialUnits_perm hj]

/-! ## 2. 第347条零起点普遍追责、三档四阶量刑、《解释》第3—4条加重情节、第357条纯度规则与第348条入罪鸿沟 -/

/-- 《刑法》第347条第1款选择性罪名的四类核心毒品实行行为。 -/
@[legal_model, legal_non_action] inductive NarcoticsCoreConduct where
  | smuggling
  | trafficking
  | transporting
  | manufacturing
  deriving DecidableEq, Repr

@[legal_model] def narcoticsCoreConducts : LegalModel (List NarcoticsCoreConduct) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 347, "1"⟩, "走私、贩卖、运输、制造毒品，无论数量多少，都应当追究刑事责任，予以刑事处罚。"⟩
     methods := [.literal, .systematic]
     supporting := []
     conclusion := "走私、贩卖、运输、制造四类实行行为任一实施均适用第347条“无论数量多少，都应当追究刑事责任”的普遍追责原则。"
     scopeNote := "同一行为人针对同一宗毒品实施两种以上行为的，实务按并列选择性罪名合并定罪，不实行数罪并罚。" },
   [ .smuggling, .trafficking, .transporting, .manufacturing ]⟩

@[legal_model] def narcoticsCoreConductsMapping :
    LegalModel.EnumerationMapping narcoticsCoreConducts where
  entries := [
      ("走私", [.smuggling]),
      ("贩卖", [.trafficking]),
      ("运输", [.transporting]),
      ("制造", [.manufacturing]) ]

private theorem narcoticsCoreConducts_anchor :
    narcoticsCoreConducts.provision = ⟨.registered "cn_08_001", "2024-03-01", 347, "1"⟩ ∧
    narcoticsCoreConducts.supporting.map (·.provision) = [] ∧
    narcoticsCoreConducts.expected = [ .smuggling, .trafficking, .transporting, .manufacturing ] := ⟨rfl, rfl, rfl⟩

/-- 《刑法》第347条第2款（第1—5项）处十五年有期徒刑、无期徒刑或者死刑并处没收财产的五项法定顶格情形。 -/
@[legal_model, legal_non_action] inductive Art347TopTierProng where
  | largeDrugQuantity
  | drugSyndicateRingleader
  | armedCoverTrafficking
  | violentResistanceSerious
  | internationalOrganizedTrafficking
  deriving DecidableEq, Repr

@[legal_model] def art347TopTierProngs : LegalModel (List Art347TopTierProng) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2"⟩, "走私、贩卖、运输、制造毒品，有下列情形之一的，处十五年有期徒刑、无期徒刑或者死刑，并处没收财产："⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2.1"⟩, "（一）走私、贩卖、运输、制造鸦片一千克以上、海洛因或者甲基苯丙胺五十克以上或者其他毒品数量大的；"⟩, .relatedProvision, "第1项鸦片一千克以上、海洛因或甲基苯丙胺五十克以上或其他毒品数量大。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2.2"⟩, "（二）走私、贩卖、运输、制造毒品集团的首要分子；"⟩, .relatedProvision, "第2项毒品集团的首要分子。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2.3"⟩, "（三）武装掩护走私、贩卖、运输、制造毒品的；"⟩, .relatedProvision, "第3项武装掩护走私、贩卖、运输、制造毒品。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2.4"⟩, "（四）以暴力抗拒检查、拘留、逮捕，情节严重的；"⟩, .relatedProvision, "第4项以暴力抗拒检查、拘留、逮捕，情节严重。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2.5"⟩, "（五）参与有组织的国际贩毒活动的。"⟩, .relatedProvision, "第5项参与有组织的国际贩毒活动。"⟩ ]
     conclusion := "第347条第2款通过1项数量大标准与4项非数量特别严重行为/身份要件共同构成顶格量刑档入口。"
     scopeNote := "具备第2项至第5项任一法定情形时，即便涉案毒品不足“数量较大”亦直接升入第347条第2款顶格档。" },
   [ .largeDrugQuantity, .drugSyndicateRingleader, .armedCoverTrafficking, .violentResistanceSerious, .internationalOrganizedTrafficking ]⟩

@[legal_model] def art347TopTierProngsMapping :
    LegalModel.EnumerationMapping art347TopTierProngs where
  entries := [
      ("其他毒品数量大", [.largeDrugQuantity]),
      ("集团的首要分子", [.drugSyndicateRingleader]),
      ("武装掩护", [.armedCoverTrafficking]),
      ("暴力抗拒检查、拘留、逮捕", [.violentResistanceSerious]),
      ("有组织的国际贩毒活动", [.internationalOrganizedTrafficking]) ]

private theorem art347TopTierProngs_anchor :
    art347TopTierProngs.provision = ⟨.registered "cn_08_001", "2024-03-01", 347, "2"⟩ ∧
    art347TopTierProngs.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 347, "2.1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "2.2"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "2.3"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "2.4"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "2.5"⟩ ] ∧
    art347TopTierProngs.expected = [ .largeDrugQuantity, .drugSyndicateRingleader, .armedCoverTrafficking, .violentResistanceSerious, .internationalOrganizedTrafficking ] := ⟨rfl, rfl, rfl⟩

/-- 《法释〔2016〕8号》第3条第1款界定“武装掩护”的法定武器弹药爆炸物类别（对比非枪爆冷兵器排除）。 -/
@[legal_model, legal_non_action] inductive ArmedCoverInstrument where
  | firearm
  | ammunition
  | explosive
  deriving DecidableEq, Repr

@[legal_model] def armedCoverInstruments : LegalModel (List ArmedCoverInstrument) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 3, "1"⟩, "在实施走私、贩卖、运输、制造毒品犯罪的过程中，携带枪支、弹药或者爆炸物用于掩护的，应当认定为刑法第三百四十七条第二款第三项规定的“武装掩护走私、贩卖、运输、制造毒品”。枪支、弹药、爆炸物种类的认定，依照相关司法解释的规定执行。"⟩
     methods := [.literal, .systematic]
     supporting := []
     conclusion := "第347条第2款第3项“武装掩护”限于携带枪支、弹药或者爆炸物用于掩护毒品犯罪。"
     scopeNote := "仅携带管制刀具、棍棒等非枪支弹药爆炸物器具的，不认定为“武装掩护”。" },
   [ .firearm, .ammunition, .explosive ]⟩

@[legal_model] def armedCoverInstrumentsMapping :
    LegalModel.EnumerationMapping armedCoverInstruments where
  entries := [
      ("枪支", [.firearm]),
      ("弹药", [.ammunition]),
      ("爆炸物", [.explosive]) ]

private theorem armedCoverInstruments_anchor :
    armedCoverInstruments.provision = ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 3, "1"⟩ ∧
    armedCoverInstruments.supporting.map (·.provision) = [] ∧
    armedCoverInstruments.expected = [ .firearm, .ammunition, .explosive ] := ⟨rfl, rfl, rfl⟩

/-- 《法释〔2016〕8号》第4条认定《刑法》第347条第4款少量毒品“情节严重”（升入三年以上七年以下有期徒刑）的六项法定情形。 -/
@[legal_model, legal_non_action] inductive Art347SmallSeriousTrigger where
  | multipleBuyersOrRepeatedActs
  | soldInRehabOrCustodyFacility
  | soldToEnrolledStudents
  | organizedOrUsedVulnerablePersons
  | stateFunctionaryOffender
  | otherSeriousCircumstance
  deriving DecidableEq, Repr

@[legal_model] def art347SmallSeriousTriggers : LegalModel (List Art347SmallSeriousTrigger) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 4, "1"⟩, "走私、贩卖、运输、制造毒品，具有下列情形之一的，应当认定为刑法第三百四十七条第四款规定的“情节严重”：\n（一）向多人贩卖毒品或者多次走私、贩卖、运输、制造毒品的；\n（二）在戒毒场所、监管场所贩卖毒品的；\n（三）向在校学生贩卖毒品的；\n（四）组织、利用残疾人、严重疾病患者、怀孕或者正在哺乳自己婴儿的妇女走私、贩卖、运输、制造毒品的；\n（五）国家工作人员走私、贩卖、运输、制造毒品的；\n（六）其他情节严重的情形。"⟩
     methods := [.literal, .systematic]
     supporting := []
     conclusion := "少量毒品（不满数量较大）具备向多人贩卖或多次实施、在戒毒监管场所贩卖、向在校学生贩卖、组织利用特殊弱势群体、国家工作人员实施或其他情节严重情形之一的，升入36至84个月量刑档。"
     scopeNote := "实务中数量接近“数量较大”起点（如达到70%即海洛因当量7至10克区间且具酌定从重情节）归入第6项“其他情节严重的情形”。" },
   [ .multipleBuyersOrRepeatedActs, .soldInRehabOrCustodyFacility, .soldToEnrolledStudents, .organizedOrUsedVulnerablePersons, .stateFunctionaryOffender, .otherSeriousCircumstance ]⟩

@[legal_model] def art347SmallSeriousTriggersMapping :
    LegalModel.EnumerationMapping art347SmallSeriousTriggers where
  entries := [
      ("向多人贩卖毒品", [.multipleBuyersOrRepeatedActs]),
      ("在戒毒场所、监管场所贩卖毒品", [.soldInRehabOrCustodyFacility]),
      ("向在校学生贩卖毒品", [.soldToEnrolledStudents]),
      ("组织、利用残疾人", [.organizedOrUsedVulnerablePersons]),
      ("国家工作人员走私", [.stateFunctionaryOffender]),
      ("其他情节严重的情形", [.otherSeriousCircumstance]) ]

private theorem art347SmallSeriousTriggers_anchor :
    art347SmallSeriousTriggers.provision = ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 4, "1"⟩ ∧
    art347SmallSeriousTriggers.supporting.map (·.provision) = [] ∧
    art347SmallSeriousTriggers.expected = [ .multipleBuyersOrRepeatedActs, .soldInRehabOrCustodyFacility, .soldToEnrolledStudents, .organizedOrUsedVulnerablePersons, .stateFunctionaryOffender, .otherSeriousCircumstance ] := ⟨rfl, rfl, rfl⟩

/-- 《刑法》第347条三档四阶量刑分流结果枚举。 -/
@[legal_model, legal_non_action] inductive Art347SentencingBand where
  | smallBasic0To36Months
  | smallSerious36To84Months
  | relativelyLarge84To180Months
  | topTier180MonthsLifeOrDeath
  deriving DecidableEq, Repr

@[legal_model] def art347SentencingBands : LegalModel (List Art347SentencingBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 347, "4"⟩, "走私、贩卖、运输、制造鸦片不满二百克、海洛因或者甲基苯丙胺不满十克或者其他少量毒品的，处三年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "3"⟩, "走私、贩卖、运输、制造鸦片二百克以上不满一千克、海洛因或者甲基苯丙胺十克以上不满五十克或者其他毒品数量较大的，处七年以上有期徒刑，并处罚金。"⟩, .relatedProvision, "第347条第3款数量较大处七年以上有期徒刑并处罚金。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2"⟩, "走私、贩卖、运输、制造毒品，有下列情形之一的，处十五年有期徒刑、无期徒刑或者死刑，并处没收财产："⟩, .relatedProvision, "第347条第2款数量大或四类特别严重情节处十五年有期徒刑、无期徒刑或者死刑并处没收财产。"⟩ ]
     conclusion := "第347条按情节与数量依次划分为少量基础档（0–36个月）、少量情节严重档（36–84个月）、数量较大档（84–180个月）与顶格档（180个月/无期/死刑）。"
     scopeNote := "各档均附加罚金或没收财产；未成年人利用教唆或向未成年人出售依第6款在对应档内从重处罚。" },
   [ .smallBasic0To36Months, .smallSerious36To84Months, .relativelyLarge84To180Months, .topTier180MonthsLifeOrDeath ]⟩

@[legal_model] def art347SentencingBandsMapping :
    LegalModel.EnumerationMapping art347SentencingBands where
  entries := [
      ("三年以下有期徒刑、拘役", [.smallBasic0To36Months]),
      ("三年以上七年以下有期徒刑", [.smallSerious36To84Months]),
      ("处七年以上有期徒刑", [.relativelyLarge84To180Months]),
      ("十五年有期徒刑、无期徒刑", [.topTier180MonthsLifeOrDeath]) ]

private theorem art347SentencingBands_anchor :
    art347SentencingBands.provision = ⟨.registered "cn_08_001", "2024-03-01", 347, "4"⟩ ∧
    art347SentencingBands.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 347, "3"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "2"⟩ ] ∧
    art347SentencingBands.expected = [ .smallBasic0To36Months, .smallSerious36To84Months, .relativelyLarge84To180Months, .topTier180MonthsLifeOrDeath ] := ⟨rfl, rfl, rfl⟩

/-- 《法释〔2016〕8号》第3条第1—2款“武装掩护”与“暴力抗拒检查、拘留、逮捕，情节严重”的审查事实输入。 -/
@[legal_model] structure Art347Para2SpecialPlotFacts where
  isSyndicateRingleader : FactStatus
  carriedGunAmmoOrExplosive : Option ArmedCoverInstrument
  usedWeaponForCoverDuringCrime : FactStatus
  violentResistanceDuringCrime : FactStatus
  enforcementDeaths : Nat
  enforcementSeriousInjuries : Nat
  multipleEnforcementMinorInjuries : FactStatus
  otherSeriousViolentResistance : FactStatus
  joinedInternationalOrganizedTrafficking : FactStatus
  deriving DecidableEq, Repr

/-- 依《法释〔2016〕8号》第3条第1款判定是否构成“武装掩护走私、贩卖、运输、制造毒品”。 -/
@[legal_model] def evalArmedCoverArt3 (f : Art347Para2SpecialPlotFacts) : FactStatus :=
  match f.carriedGunAmmoOrExplosive with
  | some _ => f.usedWeaponForCoverDuringCrime
  | none => .negated

/-- 依《法释〔2016〕8号》第3条第2款判定是否构成“以暴力抗拒检查、拘留、逮捕，情节严重”。 -/
@[legal_model] def evalViolentResistanceArt3 (f : Art347Para2SpecialPlotFacts) : FactStatus :=
  let casualtyHit := FactStatus.ofBool (decide (1 ≤ f.enforcementDeaths ∨ 1 ≤ f.enforcementSeriousInjuries))
  let severeOutcome := casualtyHit.or (f.multipleEnforcementMinorInjuries.or f.otherSeriousViolentResistance)
  f.violentResistanceDuringCrime.and severeOutcome

/-- 判定是否触发第347条第2款第2—5项任一非数量顶格升档事由。 -/
@[legal_model] def evalArt347NonQuantityTopProng (f : Art347Para2SpecialPlotFacts) : FactStatus :=
  f.isSyndicateRingleader.or
    ((evalArmedCoverArt3 f).or
      ((evalViolentResistanceArt3 f).or f.joinedInternationalOrganizedTrafficking))

/-- 《法释〔2016〕8号》第3条第1—2款对《刑法》第347条第2款“武装掩护”与“暴力抗拒检查、拘留、逮捕，情节严重”的认定模型。 -/
@[legal_model] def fashi2016_8Art3SpecialPlotModel : LegalModel (Art347Para2SpecialPlotFacts → FactStatus × FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 3, "1"⟩, "在实施走私、贩卖、运输、制造毒品犯罪的过程中，携带枪支、弹药或者爆炸物用于掩护的，应当认定为刑法第三百四十七条第二款第三项规定的“武装掩护走私、贩卖、运输、制造毒品”。枪支、弹药、爆炸物种类的认定，依照相关司法解释的规定执行。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 3, "2"⟩, "在实施走私、贩卖、运输、制造毒品犯罪的过程中，以暴力抗拒检查、拘留、逮捕，造成执法人员死亡、重伤、多人轻伤或者具有其他严重情节的，应当认定为刑法第三百四十七条第二款第四项规定的“以暴力抗拒检查、拘留、逮捕，情节严重”。"⟩, .relatedProvision, "第3条第2款暴力抗拒检查、拘留、逮捕致执法人员死亡、重伤、多人轻伤或其他严重情节。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2.3"⟩, "（三）武装掩护走私、贩卖、运输、制造毒品的；"⟩, .relatedProvision, "《刑法》第347条第2款第3项武装掩护规定。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2.4"⟩, "（四）以暴力抗拒检查、拘留、逮捕，情节严重的；"⟩, .relatedProvision, "《刑法》第347条第2款第4项暴力抗拒检查、拘留、逮捕情节严重规定。"⟩ ]
     conclusion := "武装掩护须同时具备枪支弹药爆炸物三类法定器物之一与用于掩护毒品犯罪目的；暴力抗拒须在犯罪过程中实施并造成死亡1人、重伤1人、多人轻伤或其他严重情节。"
     scopeNote := "仅携带刀具棍棒或未在毒品犯罪过程中用于掩护的，不构成武装掩护。" },
   fun f => (evalArmedCoverArt3 f, evalViolentResistanceArt3 f)⟩

private theorem fashi2016_8Art3SpecialPlotModel_anchor :
    fashi2016_8Art3SpecialPlotModel.provision = ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 3, "1"⟩ ∧
    fashi2016_8Art3SpecialPlotModel.supporting.map (·.provision) = [
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 3, "2"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "2.3"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "2.4"⟩ ] := ⟨rfl, rfl⟩

/-- 《刑法》第347条综合案件事实输入（涵盖第1—7款与《解释》第3—4条全部构成与量刑要素）。 -/
@[legal_model] structure Art347CaseFacts where
  coreConduct : NarcoticsCoreConduct
  conductConfirmed : FactStatus
  portfolio : MultiDrugPortfolio
  specialTopPlots : Art347Para2SpecialPlotFacts
  smallSeriousTrigger : Option Art347SmallSeriousTrigger
  nearThreshold70PctAggravated : Bool
  isUnitOffender : Bool
  usedOrInstigatedMinor : Bool
  soldToMinor : Bool
  deriving DecidableEq, Repr

/-- 《刑法》第347条输出结果：刑事责任状态、对应量刑档位、主刑幅度、财产刑模式、单位双罚标记及第6款涉未成年人从重标记。 -/
@[legal_model] structure Art347Disposition where
  criminalLiability : FactStatus
  sentencingBand : Option Art347SentencingBand
  custodialBracket : Option NarcoticsCustodialBracket
  propertyPenalty : Option NarcoticsPropertyPenalty
  unitDualPunishment : Bool
  minorMandatoryHeavyPunishment : Bool
  deriving DecidableEq, Repr

/-- 第347条第1款普遍追责判定：任何四类实行行为确证且未经处理毒品累计数量 `≥ 1` 公分母单位（含 `1` 毫克任何管制毒品）均应追究刑事责任。 -/
@[legal_model] def evalArt347UniversalLiability (c : Art347CaseFacts) : FactStatus :=
  let positiveQty := FactStatus.ofBool (decide (1 ≤ portfolioEquivalentUnits c.portfolio))
  c.conductConfirmed.and positiveQty

/-- 按第347条第2—6款与《解释》第1—4条核定第347条完整处断结果。 -/
@[legal_model] def evalArt347Disposition (c : Art347CaseFacts) : Art347Disposition :=
  let units := portfolioEquivalentUnits c.portfolio
  let liab := evalArt347UniversalLiability c
  if liab != .established then
    ⟨liab, none, none, none, false, false⟩
  else
    let nonQtyTop := (evalArt347NonQuantityTopProng c.specialTopPlots) == .established
    let band : Art347SentencingBand :=
      if largeQuantityThresholdUnits ≤ units || nonQtyTop then
        .topTier180MonthsLifeOrDeath
      else if relativelyLargeThresholdUnits ≤ units then
        .relativelyLarge84To180Months
      else if c.smallSeriousTrigger.isSome ||
          (nearRelativelyLarge70PctUnits ≤ units && c.nearThreshold70PctAggravated) then
        .smallSerious36To84Months
      else
        .smallBasic0To36Months
    let cust : NarcoticsCustodialBracket :=
      match band with
      | .smallBasic0To36Months => .upToThreeYearsDetentionOrSurveillance
      | .smallSerious36To84Months => .threeToSevenYearsFixed
      | .relativelyLarge84To180Months => .sevenToFifteenYearsFixed
      | .topTier180MonthsLifeOrDeath => .fifteenYearsLifeOrDeath
    let prop : NarcoticsPropertyPenalty :=
      match band with
      | .topTier180MonthsLifeOrDeath => .mandatoryConfiscation
      | _ => .mandatoryFine
    let minorHeavy := c.usedOrInstigatedMinor || c.soldToMinor
    ⟨.established, some band, some cust, some prop, c.isUnitOffender, minorHeavy⟩

/-- 《刑法》第347条第1款“无论数量多少，都应当追究刑事责任，予以刑事处罚”的零起点刑事追责模型。 -/
@[legal_model] def art347UniversalLiabilityModel : LegalModel (Art347CaseFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 347, "1"⟩, "走私、贩卖、运输、制造毒品，无论数量多少，都应当追究刑事责任，予以刑事处罚。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 357, "1"⟩, "本法所称的毒品，是指鸦片、海洛因、甲基苯丙胺（冰毒）、吗啡、大麻、可卡因以及国家规定管制的其他能够使人形成瘾癖的麻醉药品和精神药品。"⟩, .relatedProvision, "第357条第1款毒品范围界定。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "7"⟩, "对多次走私、贩卖、运输、制造毒品，未经处理的，毒品数量累计计算。"⟩, .relatedProvision, "第347条第7款多次未经处理毒品数量累计计算。"⟩ ]
     conclusion := "凡实施走私、贩卖、运输、制造毒品四类行为之一且查证属实数量为正（≥1毫克），一律进入刑事追责范围，无最低入罪克重门槛。"
     scopeNote := "数量为零或实行行为未确证时不成立既遂数量追责。" },
   evalArt347UniversalLiability⟩

private theorem art347UniversalLiabilityModel_anchor :
    art347UniversalLiabilityModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 347, "1"⟩ ∧
    art347UniversalLiabilityModel.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 357, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "7"⟩ ] := ⟨rfl, rfl⟩

/-- 《刑法》第347条第2—6款联读《法释〔2016〕8号》第1—4条的三档四阶量刑、单位双罚与涉未成年人从重处断模型。 -/
@[legal_model] def art347SentencingModel : LegalModel (Art347CaseFacts → Art347Disposition) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2"⟩, "走私、贩卖、运输、制造毒品，有下列情形之一的，处十五年有期徒刑、无期徒刑或者死刑，并处没收财产："⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "1"⟩, "走私、贩卖、运输、制造毒品，无论数量多少，都应当追究刑事责任，予以刑事处罚。"⟩, .relatedProvision, "第347条第1款零起点追责前提。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2.1"⟩, "（一）走私、贩卖、运输、制造鸦片一千克以上、海洛因或者甲基苯丙胺五十克以上或者其他毒品数量大的；"⟩, .relatedProvision, "第347条第2款第1项数量大顶格标准。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2.2"⟩, "（二）走私、贩卖、运输、制造毒品集团的首要分子；"⟩, .relatedProvision, "第347条第2款第2项集团首要分子。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2.3"⟩, "（三）武装掩护走私、贩卖、运输、制造毒品的；"⟩, .relatedProvision, "第347条第2款第3项武装掩护。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2.4"⟩, "（四）以暴力抗拒检查、拘留、逮捕，情节严重的；"⟩, .relatedProvision, "第347条第2款第4项暴力抗拒检查、拘留、逮捕情节严重。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2.5"⟩, "（五）参与有组织的国际贩毒活动的。"⟩, .relatedProvision, "第347条第2款第5项参与有组织的国际贩毒活动。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "3"⟩, "走私、贩卖、运输、制造鸦片二百克以上不满一千克、海洛因或者甲基苯丙胺十克以上不满五十克或者其他毒品数量较大的，处七年以上有期徒刑，并处罚金。"⟩, .relatedProvision, "第347条第3款数量较大七年以上有期徒刑并处罚金。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "4"⟩, "走私、贩卖、运输、制造鸦片不满二百克、海洛因或者甲基苯丙胺不满十克或者其他少量毒品的，处三年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。"⟩, .relatedProvision, "第347条第4款少量毒品三年以下及情节严重三至七年有期徒刑并处罚金。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "5"⟩, "单位犯第二款、第三款、第四款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照各该款的规定处罚。"⟩, .relatedProvision, "第347条第5款单位犯罪双罚制。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "6"⟩, "利用、教唆未成年人走私、贩卖、运输、制造毒品，或者向未成年人出售毒品的，从重处罚。"⟩, .relatedProvision, "第347条第6款利用、教唆未成年人或向未成年人出售毒品从重处罚。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩, "本法所称以上、以下、以内，包括本数。"⟩, .relatedProvision, "第99条以上、以下、以内包括本数。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 1, "1"⟩, "走私、贩卖、运输、制造、非法持有下列毒品，应当认定为刑法第三百四十七条第二款第一项、第三百四十八条规定的“其他毒品数量大”：\n（一）可卡因五十克以上；\n（二）3，4-亚甲二氧基甲基苯丙胺（MDMA）等苯丙胺类毒品（甲基苯丙胺除外）、吗啡一百克以上；\n（三）芬太尼一百二十五克以上；\n（四）甲卡西酮二百克以上；\n（五）二氢埃托啡十毫克以上；\n（六）哌替啶（度冷丁）二百五十克以上；\n（七）氯胺酮五百克以上；\n（八）美沙酮一千克以上；\n（九）曲马多、γ-羟丁酸二千克以上；\n（十）大麻油五千克、大麻脂十千克、大麻叶及大麻烟一百五十千克以上；\n（十一）可待因、丁丙诺啡五千克以上；\n（十二）三唑仑、安眠酮五十千克以上；\n（十三）阿普唑仑、恰特草一百千克以上；\n（十四）咖啡因、罂粟壳二百千克以上；\n（十五）巴比妥、苯巴比妥、安钠咖、尼美西泮二百五十千克以上；\n（十六）氯氮卓、艾司唑仑、地西泮、溴西泮五百千克以上；\n（十七）上述毒品以外的其他毒品数量大的。"⟩, .relatedProvision, "《法释〔2016〕8号》第1条其他毒品数量大标准。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 2, "1"⟩, "走私、贩卖、运输、制造、非法持有下列毒品，应当认定为刑法第三百四十七条第三款、第三百四十八条规定的“其他毒品数量较大”：\n（一）可卡因十克以上不满五十克；\n（二）3，4-亚甲二氧基甲基苯丙胺（MDMA）等苯丙胺类毒品（甲基苯丙胺除外）、吗啡二十克以上不满一百克；\n（三）芬太尼二十五克以上不满一百二十五克；\n（四）甲卡西酮四十克以上不满二百克；\n（五）二氢埃托啡二毫克以上不满十毫克；\n（六）哌替啶（度冷丁）五十克以上不满二百五十克；\n（七）氯胺酮一百克以上不满五百克；\n（八）美沙酮二百克以上不满一千克；\n（九）曲马多、γ-羟丁酸四百克以上不满二千克；\n（十）大麻油一千克以上不满五千克、大麻脂二千克以上不满十千克、大麻叶及大麻烟三十千克以上不满一百五十千克；\n（十一）可待因、丁丙诺啡一千克以上不满五千克；\n（十二）三唑仑、安眠酮十千克以上不满五十千克；\n（十三）阿普唑仑、恰特草二十千克以上不满一百千克；\n（十四）咖啡因、罂粟壳四十千克以上不满二百千克；\n（十五）巴比妥、苯巴比妥、安钠咖、尼美西泮五十千克以上不满二百五十千克；\n（十六）氯氮卓、艾司唑仑、地西泮、溴西泮一百千克以上不满五百千克；\n（十七）上述毒品以外的其他毒品数量较大的。"⟩, .relatedProvision, "《法释〔2016〕8号》第2条其他毒品数量较大标准。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 3, "1"⟩, "在实施走私、贩卖、运输、制造毒品犯罪的过程中，携带枪支、弹药或者爆炸物用于掩护的，应当认定为刑法第三百四十七条第二款第三项规定的“武装掩护走私、贩卖、运输、制造毒品”。枪支、弹药、爆炸物种类的认定，依照相关司法解释的规定执行。"⟩, .relatedProvision, "《法释〔2016〕8号》第3条第1款武装掩护认定。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 3, "2"⟩, "在实施走私、贩卖、运输、制造毒品犯罪的过程中，以暴力抗拒检查、拘留、逮捕，造成执法人员死亡、重伤、多人轻伤或者具有其他严重情节的，应当认定为刑法第三百四十七条第二款第四项规定的“以暴力抗拒检查、拘留、逮捕，情节严重”。"⟩, .relatedProvision, "《法释〔2016〕8号》第3条第2款暴力抗拒情节严重认定。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 4, "1"⟩, "走私、贩卖、运输、制造毒品，具有下列情形之一的，应当认定为刑法第三百四十七条第四款规定的“情节严重”：\n（一）向多人贩卖毒品或者多次走私、贩卖、运输、制造毒品的；\n（二）在戒毒场所、监管场所贩卖毒品的；\n（三）向在校学生贩卖毒品的；\n（四）组织、利用残疾人、严重疾病患者、怀孕或者正在哺乳自己婴儿的妇女走私、贩卖、运输、制造毒品的；\n（五）国家工作人员走私、贩卖、运输、制造毒品的；\n（六）其他情节严重的情形。"⟩, .relatedProvision, "《法释〔2016〕8号》第4条少量毒品情节严重六项情形。"⟩ ]
     conclusion := "依累计公分母单位与法定特别严重情节将第347条精确分流至四阶法定刑，同步核定单位双罚与涉未成年人法定从重。"
     scopeNote := "单位犯第2、3、4款罪时对单位判处罚金，直接负责的主管人员和其他直接责任人员适用与自然人相同的对应款项刑罚幅度。" },
   evalArt347Disposition⟩

private theorem art347SentencingModel_anchor :
    art347SentencingModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 347, "2"⟩ ∧
    art347SentencingModel.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 347, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "2.1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "2.2"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "2.3"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "2.4"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "2.5"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "3"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "4"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "5"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "6"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 1, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 2, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 3, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 3, "2"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 4, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 《刑法》第357条第2款“不以纯度折算”联读《法释〔2016〕8号》第1条第2款定点药企麻精药品按含量折算及“含量极低”鉴定守卫输入。 -/
@[legal_model] structure DrugPurityVerificationInput where
  verifiedGrossMg : Nat
  purityPercent : Nat
  isStandardStateEnterprisePharma : Bool
  pharmaActiveIngredientMg : Nat
  ultraLowPurityAdulterationSuspected : Bool
  forensicQuantificationVerified : FactStatus
  deriving DecidableEq, Repr

/-- 纯度与鉴定规则核验输出：可采纳的有效涉案毫克数（`none` 表示含量极低掺假尚未完成定量鉴定，禁止机械按毛重升格）及是否排除机械顶格重刑。 -/
@[legal_model] structure DrugPurityVerificationResult where
  admissibleEffectiveMg : Option Nat
  mechanicalEscalationBlocked : Bool
  deriving DecidableEq, Repr

/-- 依《刑法》第357条第2款与《解释》第1条第2款计算法定有效毫克数：
1. 含量极低掺假混合物在定量鉴定未确证前阻断机械毛重升格（返回 `none` 且 `mechanicalEscalationBlocked = true`）；
2. 国家定点生产企业按标准规格生产的麻精药品按药品中毒品成分含量 `pharmaActiveIngredientMg` 认定；
3. 普通非法毒品严格按查证属实毛重 `verifiedGrossMg` 计算，不以 `purityPercent` 纯度折算。 -/
@[legal_model] def evalDrugPurityRule (x : DrugPurityVerificationInput) : DrugPurityVerificationResult :=
  if x.ultraLowPurityAdulterationSuspected && x.forensicQuantificationVerified != .established then
    ⟨none, true⟩
  else if x.isStandardStateEnterprisePharma then
    ⟨some x.pharmaActiveIngredientMg, false⟩
  else
    ⟨some x.verifiedGrossMg, false⟩

/-- 《刑法》第357条第2款“不以纯度折算”联读《法释〔2016〕8号》第1条第2款定点药企麻精药品含量折算与掺假异常鉴定守卫模型。 -/
@[legal_model] def art357PurityCalculationModel : LegalModel (DrugPurityVerificationInput → DrugPurityVerificationResult) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 357, "2"⟩, "毒品的数量以查证属实的走私、贩卖、运输、制造、非法持有毒品的数量计算，不以纯度折算。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 357, "1"⟩, "本法所称的毒品，是指鸦片、海洛因、甲基苯丙胺（冰毒）、吗啡、大麻、可卡因以及国家规定管制的其他能够使人形成瘾癖的麻醉药品和精神药品。"⟩, .relatedProvision, "第357条第1款麻醉药品和精神药品属毒品范畴。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 1, "2"⟩, "国家定点生产企业按照标准规格生产的麻醉药品或者精神药品被用于毒品犯罪的，根据药品中毒品成分的含量认定涉案毒品数量。"⟩, .relatedProvision, "《法释〔2016〕8号》第1条第2款国家定点生产企业标准规格麻精药品按毒品成分含量认定数量。"⟩ ]
     conclusion := "普通非法毒品数量对纯度百分比保持严格不变；国家定点企业标准规格麻精药品按有效毒品成分毫克数认定；大量掺假含量极低嫌疑未经定量鉴定确证前阻断机械毛重升档。"
     scopeNote := "鉴定确证后的大量掺假案件在死刑适用等重刑裁量中另依司法政策审慎把关。" },
   evalDrugPurityRule⟩

private theorem art357PurityCalculationModel_anchor :
    art357PurityCalculationModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 357, "2"⟩ ∧
    art357PurityCalculationModel.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 357, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 1, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 《法释〔2016〕8号》第5条认定《刑法》第348条非法持有毒品“数量较大”基础上“情节严重”（升入36–84个月）的四项法定情形。 -/
@[legal_model, legal_non_action] inductive Art348PossessionSeriousTrigger where
  | possessedInRehabOrCustodyFacility
  | usedOrInstigatedMinorToPossess
  | stateFunctionaryPossessor
  | otherSeriousPossessionPlot
  deriving DecidableEq, Repr

@[legal_model] def art348PossessionSeriousTriggers : LegalModel (List Art348PossessionSeriousTrigger) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 5, "1"⟩, "非法持有毒品达到刑法第三百四十八条或者本解释第二条规定的“数量较大”标准，且具有下列情形之一的，应当认定为刑法第三百四十八条规定的“情节严重”：\n（一）在戒毒场所、监管场所非法持有毒品的；\n（二）利用、教唆未成年人非法持有毒品的；\n（三）国家工作人员非法持有毒品的；\n（四）其他情节严重的情形。"⟩
     methods := [.literal, .systematic]
     supporting := []
     conclusion := "非法持有毒品已达“数量较大”标准（不满数量大）且具有在戒毒监管场所持有、利用教唆未成年人持有、国家工作人员持有或其他情节严重情形之一的，处三年以上七年以下有期徒刑并处罚金。"
     scopeNote := "未达“数量较大”标准（如海洛因不满10克）的单纯非法持有行为不构成第348条犯罪。" },
   [ .possessedInRehabOrCustodyFacility, .usedOrInstigatedMinorToPossess, .stateFunctionaryPossessor, .otherSeriousPossessionPlot ]⟩

@[legal_model] def art348PossessionSeriousTriggersMapping :
    LegalModel.EnumerationMapping art348PossessionSeriousTriggers where
  entries := [
      ("在戒毒场所、监管场所非法持有", [.possessedInRehabOrCustodyFacility]),
      ("利用、教唆未成年人非法持有", [.usedOrInstigatedMinorToPossess]),
      ("国家工作人员非法持有", [.stateFunctionaryPossessor]),
      ("其他情节严重的情形", [.otherSeriousPossessionPlot]) ]

private theorem art348PossessionSeriousTriggers_anchor :
    art348PossessionSeriousTriggers.provision = ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 5, "1"⟩ ∧
    art348PossessionSeriousTriggers.supporting.map (·.provision) = [] ∧
    art348PossessionSeriousTriggers.expected = [ .possessedInRehabOrCustodyFacility, .usedOrInstigatedMinorToPossess, .stateFunctionaryPossessor, .otherSeriousPossessionPlot ] := ⟨rfl, rfl, rfl⟩

/-- 《刑法》第348条非法持有毒品罪的三档法定处断阶梯。 -/
@[legal_model, legal_non_action] inductive Art348PossessionBand where
  | relativelyLargeBasic0To36Months
  | relativelyLargeSerious36To84Months
  | largeQuantity84MonthsPlusOrLife
  deriving DecidableEq, Repr

@[legal_model] def art348PossessionBands : LegalModel (List Art348PossessionBand) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 348, "1"⟩, "非法持有鸦片一千克以上、海洛因或者甲基苯丙胺五十克以上或者其他毒品数量大的，处七年以上有期徒刑或者无期徒刑，并处罚金；非法持有鸦片二百克以上不满一千克、海洛因或者甲基苯丙胺十克以上不满五十克或者其他毒品数量较大的，处三年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。"⟩
     methods := [.literal, .systematic]
     supporting := []
     conclusion := "第348条以“数量较大”为入罪底线，依次配置数量较大基础档（0–36个月）、数量较大情节严重档（36–84个月）与数量大档（84个月以上或无期徒刑），各档均并处罚金。"
     scopeNote := "不满“数量较大”且无走私贩卖运输制造故意的单纯持有依《治安管理处罚法》第72条给予行政处罚。" },
   [ .relativelyLargeBasic0To36Months, .relativelyLargeSerious36To84Months, .largeQuantity84MonthsPlusOrLife ]⟩

@[legal_model] def art348PossessionBandsMapping :
    LegalModel.EnumerationMapping art348PossessionBands where
  entries := [
      ("三年以下有期徒刑、拘役", [.relativelyLargeBasic0To36Months]),
      ("三年以上七年以下有期徒刑", [.relativelyLargeSerious36To84Months]),
      ("七年以上有期徒刑或者无期徒刑", [.largeQuantity84MonthsPlusOrLife]) ]

private theorem art348PossessionBands_anchor :
    art348PossessionBands.provision = ⟨.registered "cn_08_001", "2024-03-01", 348, "1"⟩ ∧
    art348PossessionBands.supporting.map (·.provision) = [] ∧
    art348PossessionBands.expected = [ .relativelyLargeBasic0To36Months, .relativelyLargeSerious36To84Months, .largeQuantity84MonthsPlusOrLife ] := ⟨rfl, rfl, rfl⟩

/-- 《刑法》第348条非法持有毒品案件输入（排除第347条走私、贩卖、运输、制造故意后的单纯非法持有状态）。 -/
@[legal_model] structure Art348PossessionFacts where
  possessionConfirmed : FactStatus
  noArt347TraffickingIntent : FactStatus
  portfolio : MultiDrugPortfolio
  seriousTrigger : Option Art348PossessionSeriousTrigger
  deriving DecidableEq, Repr

/-- 《刑法》第348条处断输出（`none` 表示不构成非法持有毒品罪或已转入第347条评价）。 -/
@[legal_model] structure Art348Disposition where
  criminalLiability : FactStatus
  possessionBand : Option Art348PossessionBand
  custodialBracket : Option NarcoticsCustodialBracket
  propertyPenalty : Option NarcoticsPropertyPenalty
  deriving DecidableEq, Repr

/-- 依《刑法》第348条与《解释》第1、2、5条核定非法持有毒品罪入罪与三档量刑。 -/
@[legal_model] def evalArt348Disposition (f : Art348PossessionFacts) : Art348Disposition :=
  let units := portfolioEquivalentUnits f.portfolio
  let thresholdMet := FactStatus.ofBool (decide (relativelyLargeThresholdUnits ≤ units))
  let liab := f.possessionConfirmed.and (f.noArt347TraffickingIntent.and thresholdMet)
  if liab != .established then
    ⟨liab, none, none, none⟩
  else if largeQuantityThresholdUnits ≤ units then
    ⟨.established, some .largeQuantity84MonthsPlusOrLife, some .sevenYearsPlusOrLife, some .mandatoryFine⟩
  else if f.seriousTrigger.isSome then
    ⟨.established, some .relativelyLargeSerious36To84Months, some .threeToSevenYearsFixed, some .mandatoryFine⟩
  else
    ⟨.established, some .relativelyLargeBasic0To36Months, some .upToThreeYearsDetentionOrSurveillance, some .mandatoryFine⟩

/-- 《刑法》第348条联读《法释〔2016〕8号》第1、2、5条的非法持有毒品罪“数量较大”入罪门槛与三档量刑模型。 -/
@[legal_model] def art348IllegalPossessionModel : LegalModel (Art348PossessionFacts → Art348Disposition) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 348, "1"⟩, "非法持有鸦片一千克以上、海洛因或者甲基苯丙胺五十克以上或者其他毒品数量大的，处七年以上有期徒刑或者无期徒刑，并处罚金；非法持有鸦片二百克以上不满一千克、海洛因或者甲基苯丙胺十克以上不满五十克或者其他毒品数量较大的，处三年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩, "本法所称以上、以下、以内，包括本数。"⟩, .relatedProvision, "第99条以上、以下、以内包括本数。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 1, "1"⟩, "走私、贩卖、运输、制造、非法持有下列毒品，应当认定为刑法第三百四十七条第二款第一项、第三百四十八条规定的“其他毒品数量大”：\n（一）可卡因五十克以上；\n（二）3，4-亚甲二氧基甲基苯丙胺（MDMA）等苯丙胺类毒品（甲基苯丙胺除外）、吗啡一百克以上；\n（三）芬太尼一百二十五克以上；\n（四）甲卡西酮二百克以上；\n（五）二氢埃托啡十毫克以上；\n（六）哌替啶（度冷丁）二百五十克以上；\n（七）氯胺酮五百克以上；\n（八）美沙酮一千克以上；\n（九）曲马多、γ-羟丁酸二千克以上；\n（十）大麻油五千克、大麻脂十千克、大麻叶及大麻烟一百五十千克以上；\n（十一）可待因、丁丙诺啡五千克以上；\n（十二）三唑仑、安眠酮五十千克以上；\n（十三）阿普唑仑、恰特草一百千克以上；\n（十四）咖啡因、罂粟壳二百千克以上；\n（十五）巴比妥、苯巴比妥、安钠咖、尼美西泮二百五十千克以上；\n（十六）氯氮卓、艾司唑仑、地西泮、溴西泮五百千克以上；\n（十七）上述毒品以外的其他毒品数量大的。"⟩, .relatedProvision, "《法释〔2016〕8号》第1条第1款其他毒品数量大标准。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 2, "1"⟩, "走私、贩卖、运输、制造、非法持有下列毒品，应当认定为刑法第三百四十七条第三款、第三百四十八条规定的“其他毒品数量较大”：\n（一）可卡因十克以上不满五十克；\n（二）3，4-亚甲二氧基甲基苯丙胺（MDMA）等苯丙胺类毒品（甲基苯丙胺除外）、吗啡二十克以上不满一百克；\n（三）芬太尼二十五克以上不满一百二十五克；\n（四）甲卡西酮四十克以上不满二百克；\n（五）二氢埃托啡二毫克以上不满十毫克；\n（六）哌替啶（度冷丁）五十克以上不满二百五十克；\n（七）氯胺酮一百克以上不满五百克；\n（八）美沙酮二百克以上不满一千克；\n（九）曲马多、γ-羟丁酸四百克以上不满二千克；\n（十）大麻油一千克以上不满五千克、大麻脂二千克以上不满十千克、大麻叶及大麻烟三十千克以上不满一百五十千克；\n（十一）可待因、丁丙诺啡一千克以上不满五千克；\n（十二）三唑仑、安眠酮十千克以上不满五十千克；\n（十三）阿普唑仑、恰特草二十千克以上不满一百千克；\n（十四）咖啡因、罂粟壳四十千克以上不满二百千克；\n（十五）巴比妥、苯巴比妥、安钠咖、尼美西泮五十千克以上不满二百五十千克；\n（十六）氯氮卓、艾司唑仑、地西泮、溴西泮一百千克以上不满五百千克；\n（十七）上述毒品以外的其他毒品数量较大的。"⟩, .relatedProvision, "《法释〔2016〕8号》第2条第1款其他毒品数量较大标准。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 5, "1"⟩, "非法持有毒品达到刑法第三百四十八条或者本解释第二条规定的“数量较大”标准，且具有下列情形之一的，应当认定为刑法第三百四十八条规定的“情节严重”：\n（一）在戒毒场所、监管场所非法持有毒品的；\n（二）利用、教唆未成年人非法持有毒品的；\n（三）国家工作人员非法持有毒品的；\n（四）其他情节严重的情形。"⟩, .relatedProvision, "《法释〔2016〕8号》第5条非法持有毒品达到数量较大且具四类情形之一认定情节严重。"⟩ ]
     conclusion := "单纯非法持有毒品仅在累计单位达到600,000,000（如海洛因/甲基苯丙胺≥10,000毫克、鸦片≥200,000毫克）时入罪，最高法定刑为无期徒刑并处罚金。"
     scopeNote := "已查明走私、贩卖、运输、制造故意或行为的，直接适用第347条而不适用第348条兜底罪名。" },
   evalArt348Disposition⟩

private theorem art348IllegalPossessionModel_anchor :
    art348IllegalPossessionModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 348, "1"⟩ ∧
    art348IllegalPossessionModel.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 1, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 2, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 5, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 5（第347条第1款“无论数量多少”零起点普遍追责充要定理）：
对全部四类核心行为（走私、贩卖、运输、制造）与任意涉案清单 `p`，刑事责任确证当且仅当行为确证且未经处理累计单位 `≥ 1`；
特别地，对任意基准毒品 `sd` 或司法解释毒品 `jd`，仅 `1` 毫克（`mg = 1`）即确证成立第347条刑事责任，而 `0` 毫克恒否定。 -/
theorem art347_zero_minimum_universal_liability_iff
    (c : Art347CaseFacts) (act : NarcoticsCoreConduct)
    (sd : StatutoryNarcoticDrug) (jd : JudicialNarcoticDrug) :
    (art347UniversalLiabilityModel.expected c = .established ↔
      c.conductConfirmed = .established ∧ 1 ≤ portfolioEquivalentUnits c.portfolio) ∧
    art347UniversalLiabilityModel.expected
      { c with coreConduct := act, conductConfirmed := .established,
               portfolio := ⟨[⟨sd, 1, true⟩], []⟩ } = .established ∧
    art347UniversalLiabilityModel.expected
      { c with coreConduct := act, conductConfirmed := .established,
               portfolio := ⟨[], [⟨jd, 1, true⟩]⟩ } = .established ∧
    art347UniversalLiabilityModel.expected
      { c with coreConduct := act, conductConfirmed := .established,
               portfolio := ⟨[⟨sd, 0, true⟩], [⟨jd, 0, true⟩]⟩ } = .negated := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · cases hconf : c.conductConfirmed <;>
      by_cases hq : 1 ≤ portfolioEquivalentUnits c.portfolio <;>
      simp [art347UniversalLiabilityModel, evalArt347UniversalLiability,
        FactStatus.and, FactStatus.ofBool, hconf, hq]
  · cases sd <;> rfl
  · cases jd <;> rfl
  · cases sd <;> cases jd <;> rfl

/-- 定理 6（第347条贩运制毒 `1` 毫克入罪与第348条单纯非法持有 `[1, 9_999]` 毫克非罪的结构鸿沟定理）：
对任意处于 `[1, 9_999]` 毫克区间的海洛因或甲基苯丙胺（或任意 `1 ≤ units < 600_000_000` 的毒品清单，如 `1..199,999` 毫克鸦片、`1` 毫克二氢埃托啡）：
1. 实施走私、贩卖、运输、制造任一行为时，第347条恒成立犯罪并判处刑罚（`sentencingBand.isSome = true`）；
2. 无贩运制毒故意的单纯持有行为在**同一毫克数量**下，即使叠加《解释》第5条任意加重身份/场所要素 `trig`，在第348条下仍恒不构成犯罪（`criminalLiability = .negated` 且 `possessionBand = none`）！ -/
theorem art347_vs_art348_subthreshold_criminality_gap
    (act : NarcoticsCoreConduct)
    (p : MultiDrugPortfolio)
    (trig : Option Art348PossessionSeriousTrigger)
    (hpos : 1 ≤ portfolioEquivalentUnits p)
    (hsub : portfolioEquivalentUnits p < relativelyLargeThresholdUnits) :
    (art347SentencingModel.expected
      { coreConduct := act
        conductConfirmed := .established
        portfolio := p
        specialTopPlots := (⟨.negated, none, .negated, .negated, 0, 0, .negated, .negated, .negated⟩ : Art347Para2SpecialPlotFacts)
        smallSeriousTrigger := none
        nearThreshold70PctAggravated := false
        isUnitOffender := false
        usedOrInstigatedMinor := false
        soldToMinor := false }).criminalLiability = .established ∧
    ((art347SentencingModel.expected
      { coreConduct := act
        conductConfirmed := .established
        portfolio := p
        specialTopPlots := (⟨.negated, none, .negated, .negated, 0, 0, .negated, .negated, .negated⟩ : Art347Para2SpecialPlotFacts)
        smallSeriousTrigger := none
        nearThreshold70PctAggravated := false
        isUnitOffender := false
        usedOrInstigatedMinor := false
        soldToMinor := false }).sentencingBand).isSome = true ∧
    (art348IllegalPossessionModel.expected
      { possessionConfirmed := .established
        noArt347TraffickingIntent := .established
        portfolio := p
        seriousTrigger := trig }) = ⟨.negated, none, none, none⟩ ∧
    (∀ mg : Nat, 1 ≤ mg → mg ≤ 9_999 →
      (art347SentencingModel.expected
        { coreConduct := .trafficking
          conductConfirmed := .established
          portfolio := ⟨[⟨.heroin, mg, true⟩], []⟩
          specialTopPlots := (⟨.negated, none, .negated, .negated, 0, 0, .negated, .negated, .negated⟩ : Art347Para2SpecialPlotFacts)
          smallSeriousTrigger := none
          nearThreshold70PctAggravated := false
          isUnitOffender := false
          usedOrInstigatedMinor := false
          soldToMinor := false }).criminalLiability = .established ∧
      (art348IllegalPossessionModel.expected
        { possessionConfirmed := .established
          noArt347TraffickingIntent := .established
          portfolio := ⟨[⟨.heroin, mg, true⟩], []⟩
          seriousTrigger := trig }).criminalLiability = .negated) := by
  have hnotRel : ¬ (relativelyLargeThresholdUnits ≤ portfolioEquivalentUnits p) := Nat.not_le.mpr hsub
  have hnotLarge : ¬ (largeQuantityThresholdUnits ≤ portfolioEquivalentUnits p) := by
    unfold relativelyLargeThresholdUnits at hsub
    unfold largeQuantityThresholdUnits
    omega
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp [art347SentencingModel, evalArt347Disposition, evalArt347UniversalLiability,
      FactStatus.and, FactStatus.ofBool, hpos]
  · simp [art347SentencingModel, evalArt347Disposition, evalArt347UniversalLiability,
      evalArt347NonQuantityTopProng, evalArmedCoverArt3, evalViolentResistanceArt3,
      FactStatus.and, FactStatus.or, FactStatus.ofBool,
      hpos, hnotLarge, hnotRel]
  · simp [art348IllegalPossessionModel, evalArt348Disposition,
      FactStatus.and, FactStatus.ofBool, hnotRel]
  · intro mg h1 h9999
    have hu1 : 1 ≤ portfolioEquivalentUnits ⟨[⟨.heroin, mg, true⟩], []⟩ := by
      simp [portfolioEquivalentUnits, sumStatutoryUnits, sumJudicialUnits,
        statutoryBatchUnits, statutoryUnitWeightPerMg]; omega
    have husub : ¬ (relativelyLargeThresholdUnits ≤
        portfolioEquivalentUnits ⟨[⟨.heroin, mg, true⟩], []⟩) := by
      simp [portfolioEquivalentUnits, sumStatutoryUnits, sumJudicialUnits,
        statutoryBatchUnits, statutoryUnitWeightPerMg, relativelyLargeThresholdUnits]; omega
    simp [art347SentencingModel, evalArt347Disposition, evalArt347UniversalLiability,
      art348IllegalPossessionModel, evalArt348Disposition,
      FactStatus.and, FactStatus.ofBool, hu1, husub]

/-- 定理 7（第347条第2—4款 × 《法释〔2016〕8号》第1—4条三档四阶量刑完整充要分流与 `7g/10g/50g` 临界边界定理）：
在实行行为确证且 `units ≥ 1` 下：
1. 升入顶格档（15年/无期/死刑 + 没收财产）当且仅当 `units ≥ 3_000_000_000`（如海洛因 `≥ 50,000` mg）或具备第347条第2款第2—5项任一非数量顶格情节（证明仅 `1` mg 毒品叠加武装掩护或集团首要分子即跨三级直达顶格档！）；
2. 处数量较大档（`84–180` 个月 + 罚金）当且仅当无非数量顶格情节且 `600_000_000 ≤ units < 3_000_000_000`（海洛因 `[10,000, 50,000)` mg）；
3. 处少量情节严重档（`36–84` 个月 + 罚金）当且仅当无非数量顶格情节、`units < 600_000_000`，且命中《解释》第4条明列情形或处于 `[420_000_000, 600_000_000)`（海洛因 `[7,000, 10,000)` mg）接近起点加重区间；
4. 其余 `[1, 600_000_000)` 案件处少量基础档（`0–36` 个月 + 罚金）。 -/
theorem art347_three_tier_and_subtier_sentencing_iff
    (c : Art347CaseFacts)
    (hconf : c.conductConfirmed = .established)
    (hpos : 1 ≤ portfolioEquivalentUnits c.portfolio) :
    ((art347SentencingModel.expected c).sentencingBand = some .topTier180MonthsLifeOrDeath ↔
      largeQuantityThresholdUnits ≤ portfolioEquivalentUnits c.portfolio ∨
      evalArt347NonQuantityTopProng c.specialTopPlots = .established) ∧
    ((art347SentencingModel.expected c).sentencingBand = some .relativelyLarge84To180Months ↔
      portfolioEquivalentUnits c.portfolio < largeQuantityThresholdUnits ∧
      evalArt347NonQuantityTopProng c.specialTopPlots ≠ .established ∧
      relativelyLargeThresholdUnits ≤ portfolioEquivalentUnits c.portfolio) ∧
    ((art347SentencingModel.expected c).sentencingBand = some .smallSerious36To84Months ↔
      portfolioEquivalentUnits c.portfolio < relativelyLargeThresholdUnits ∧
      evalArt347NonQuantityTopProng c.specialTopPlots ≠ .established ∧
      (c.smallSeriousTrigger.isSome = true ∨
        (nearRelativelyLarge70PctUnits ≤ portfolioEquivalentUnits c.portfolio ∧
         c.nearThreshold70PctAggravated = true))) ∧
    ((art347SentencingModel.expected c).sentencingBand = some .smallBasic0To36Months ↔
      portfolioEquivalentUnits c.portfolio < relativelyLargeThresholdUnits ∧
      evalArt347NonQuantityTopProng c.specialTopPlots ≠ .established ∧
      c.smallSeriousTrigger.isSome = false ∧
      ¬ (nearRelativelyLarge70PctUnits ≤ portfolioEquivalentUnits c.portfolio ∧
         c.nearThreshold70PctAggravated = true)) ∧
    (art347SentencingModel.expected
      { coreConduct := .trafficking, conductConfirmed := .established,
        portfolio := ⟨[⟨.heroin, 6_999, true⟩], []⟩,
        specialTopPlots := (⟨.negated, none, .negated, .negated, 0, 0, .negated, .negated, .negated⟩ : Art347Para2SpecialPlotFacts), smallSeriousTrigger := none,
        nearThreshold70PctAggravated := true, isUnitOffender := false,
        usedOrInstigatedMinor := false, soldToMinor := false }).sentencingBand =
      some .smallBasic0To36Months ∧
    (art347SentencingModel.expected
      { coreConduct := .trafficking, conductConfirmed := .established,
        portfolio := ⟨[⟨.heroin, 7_000, true⟩], []⟩,
        specialTopPlots := (⟨.negated, none, .negated, .negated, 0, 0, .negated, .negated, .negated⟩ : Art347Para2SpecialPlotFacts), smallSeriousTrigger := none,
        nearThreshold70PctAggravated := true, isUnitOffender := false,
        usedOrInstigatedMinor := false, soldToMinor := false }).sentencingBand =
      some .smallSerious36To84Months ∧
    (art347SentencingModel.expected
      { coreConduct := .smuggling, conductConfirmed := .established,
        portfolio := ⟨[⟨.heroin, 1, true⟩], []⟩,
        specialTopPlots := (⟨.negated, some .firearm, .established, .negated, 0, 0, .negated, .negated, .negated⟩ : Art347Para2SpecialPlotFacts),
        smallSeriousTrigger := none, nearThreshold70PctAggravated := false,
        isUnitOffender := false, usedOrInstigatedMinor := false, soldToMinor := false }).sentencingBand =
      some .topTier180MonthsLifeOrDeath := by
  have hliab : evalArt347UniversalLiability c = .established := by
    simp [evalArt347UniversalLiability, FactStatus.and, FactStatus.ofBool, hconf, hpos]
  have hrelImpLarge : ∀ u, u < relativelyLargeThresholdUnits → u < largeQuantityThresholdUnits := by
    intro u hu; unfold relativelyLargeThresholdUnits at hu; unfold largeQuantityThresholdUnits; omega
  refine ⟨?_, ?_, ?_, ?_, by decide, by decide, by decide⟩
  · by_cases hL : largeQuantityThresholdUnits ≤ portfolioEquivalentUnits c.portfolio <;>
      cases hN : evalArt347NonQuantityTopProng c.specialTopPlots <;>
      by_cases hR : relativelyLargeThresholdUnits ≤ portfolioEquivalentUnits c.portfolio <;>
      cases hS : c.smallSeriousTrigger <;>
      by_cases h70 : nearRelativelyLarge70PctUnits ≤ portfolioEquivalentUnits c.portfolio <;>
      cases hAg : c.nearThreshold70PctAggravated <;>
      simp [art347SentencingModel, evalArt347Disposition, hliab, hL, hN, hR, hS, h70, hAg]
  · by_cases hL : largeQuantityThresholdUnits ≤ portfolioEquivalentUnits c.portfolio <;>
      cases hN : evalArt347NonQuantityTopProng c.specialTopPlots <;>
      by_cases hR : relativelyLargeThresholdUnits ≤ portfolioEquivalentUnits c.portfolio <;>
      cases hS : c.smallSeriousTrigger <;>
      by_cases h70 : nearRelativelyLarge70PctUnits ≤ portfolioEquivalentUnits c.portfolio <;>
      cases hAg : c.nearThreshold70PctAggravated <;>
      simp [art347SentencingModel, evalArt347Disposition, hliab, hL, hN, hR, hS, h70, hAg] <;>
      omega
  · by_cases hR : relativelyLargeThresholdUnits ≤ portfolioEquivalentUnits c.portfolio
    · have hnotlt : ¬ (portfolioEquivalentUnits c.portfolio < relativelyLargeThresholdUnits) := Nat.not_lt.mpr hR
      by_cases hL : largeQuantityThresholdUnits ≤ portfolioEquivalentUnits c.portfolio <;>
        cases hN : evalArt347NonQuantityTopProng c.specialTopPlots <;>
        simp [art347SentencingModel, evalArt347Disposition, hliab, hL, hN, hR, hnotlt]
    · have hltR : portfolioEquivalentUnits c.portfolio < relativelyLargeThresholdUnits := Nat.lt_of_not_le hR
      have hnotL : ¬ (largeQuantityThresholdUnits ≤ portfolioEquivalentUnits c.portfolio) :=
        Nat.not_le.mpr (hrelImpLarge _ hltR)
      cases hN : evalArt347NonQuantityTopProng c.specialTopPlots <;>
        cases hS : c.smallSeriousTrigger <;>
        by_cases h70 : nearRelativelyLarge70PctUnits ≤ portfolioEquivalentUnits c.portfolio <;>
        cases hAg : c.nearThreshold70PctAggravated <;>
        simp [art347SentencingModel, evalArt347Disposition, hliab, hnotL, hN, hR, hltR, hS, h70, hAg]
  · by_cases hR : relativelyLargeThresholdUnits ≤ portfolioEquivalentUnits c.portfolio
    · have hnotlt : ¬ (portfolioEquivalentUnits c.portfolio < relativelyLargeThresholdUnits) := Nat.not_lt.mpr hR
      by_cases hL : largeQuantityThresholdUnits ≤ portfolioEquivalentUnits c.portfolio <;>
        cases hN : evalArt347NonQuantityTopProng c.specialTopPlots <;>
        simp [art347SentencingModel, evalArt347Disposition, hliab, hL, hN, hR, hnotlt]
    · have hltR : portfolioEquivalentUnits c.portfolio < relativelyLargeThresholdUnits := Nat.lt_of_not_le hR
      have hnotL : ¬ (largeQuantityThresholdUnits ≤ portfolioEquivalentUnits c.portfolio) :=
        Nat.not_le.mpr (hrelImpLarge _ hltR)
      cases hN : evalArt347NonQuantityTopProng c.specialTopPlots <;>
        cases hS : c.smallSeriousTrigger <;>
        by_cases h70 : nearRelativelyLarge70PctUnits ≤ portfolioEquivalentUnits c.portfolio <;>
        cases hAg : c.nearThreshold70PctAggravated <;>
        simp [art347SentencingModel, evalArt347Disposition, hliab, hnotL, hN, hR, hltR, hS, h70, hAg]

/-- 定理 8（《法释〔2016〕8号》第3条第1—2款武装掩护枪爆限定与暴力抗拒伤亡门槛充要定理）：
1. 第3条第1款“武装掩护”确证当且仅当携带枪支、弹药或爆炸物（`some w`）且用于掩护毒品犯罪确证；未携带枪爆器具或虽携带但非用于掩护的恒不成立；
2. 第3条第2款“暴力抗拒检查、拘留、逮捕，情节严重”确证当且仅当犯罪过程中暴力抗拒确证，且造成执法人员死亡 `≥ 1` 人、重伤 `≥ 1` 人、多人轻伤或其他严重情节之一。 -/
theorem fashi2016_8_art3_armed_cover_and_violent_resistance_iff
    (f : Art347Para2SpecialPlotFacts) :
    ((fashi2016_8Art3SpecialPlotModel.expected f).1 = .established ↔
      (∃ w : ArmedCoverInstrument, f.carriedGunAmmoOrExplosive = some w) ∧
      f.usedWeaponForCoverDuringCrime = .established) ∧
    ((fashi2016_8Art3SpecialPlotModel.expected f).1 = .negated ↔
      f.carriedGunAmmoOrExplosive = none ∨ f.usedWeaponForCoverDuringCrime = .negated) ∧
    ((fashi2016_8Art3SpecialPlotModel.expected f).2 = .established ↔
      f.violentResistanceDuringCrime = .established ∧
      (1 ≤ f.enforcementDeaths ∨
       1 ≤ f.enforcementSeriousInjuries ∨
       f.multipleEnforcementMinorInjuries = .established ∨
       f.otherSeriousViolentResistance = .established)) := by
  refine ⟨?_, ?_, ?_⟩
  · cases hw : f.carriedGunAmmoOrExplosive with
    | none => simp [fashi2016_8Art3SpecialPlotModel, evalArmedCoverArt3, hw]
    | some w =>
      cases hu : f.usedWeaponForCoverDuringCrime <;>
        simp [fashi2016_8Art3SpecialPlotModel, evalArmedCoverArt3, hw, hu]
  · cases hw : f.carriedGunAmmoOrExplosive with
    | none => simp [fashi2016_8Art3SpecialPlotModel, evalArmedCoverArt3, hw]
    | some w =>
      cases hu : f.usedWeaponForCoverDuringCrime <;>
        simp [fashi2016_8Art3SpecialPlotModel, evalArmedCoverArt3, hw, hu]
  · by_cases hd : 1 ≤ f.enforcementDeaths <;>
      by_cases hs : 1 ≤ f.enforcementSeriousInjuries <;>
      cases hv : f.violentResistanceDuringCrime <;>
      cases hm : f.multipleEnforcementMinorInjuries <;>
      cases ho : f.otherSeriousViolentResistance <;>
      simp [fashi2016_8Art3SpecialPlotModel, evalViolentResistanceArt3,
        FactStatus.and, FactStatus.or, FactStatus.ofBool, hd, hs, hv, hm, ho]

/-- 定理 9（第347条第5款单位犯罪双罚同档等值定理与第6款涉未成年人法定从重充要定理）：
在实行行为确证且数量为正时：
1. 单位犯第347条第2、3、4款罪的，对单位判处罚金，且直接负责的主管人员和其他直接责任人员所适用的量刑档位、主刑幅度及财产刑模式与同事实自然人犯罪完全一致（不因单位犯罪降档）；
2. 第347条第6款法定“从重处罚”触发当且仅当利用、教唆未成年人实施走私贩卖运输制造毒品或向未成年人出售毒品。 -/
theorem art347_unit_offence_and_minor_aggravation_iff
    (c : Art347CaseFacts)
    (hconf : c.conductConfirmed = .established)
    (hpos : 1 ≤ portfolioEquivalentUnits c.portfolio) :
    (art347SentencingModel.expected { c with isUnitOffender := true }).sentencingBand =
      (art347SentencingModel.expected { c with isUnitOffender := false }).sentencingBand ∧
    (art347SentencingModel.expected { c with isUnitOffender := true }).custodialBracket =
      (art347SentencingModel.expected { c with isUnitOffender := false }).custodialBracket ∧
    (art347SentencingModel.expected { c with isUnitOffender := true }).propertyPenalty =
      (art347SentencingModel.expected { c with isUnitOffender := false }).propertyPenalty ∧
    (art347SentencingModel.expected { c with isUnitOffender := true }).unitDualPunishment = true ∧
    (art347SentencingModel.expected { c with isUnitOffender := false }).unitDualPunishment = false ∧
    ((art347SentencingModel.expected c).minorMandatoryHeavyPunishment = true ↔
      c.usedOrInstigatedMinor = true ∨ c.soldToMinor = true) := by
  have hliabT : evalArt347UniversalLiability { c with isUnitOffender := true } = .established := by
    simp [evalArt347UniversalLiability, FactStatus.and, FactStatus.ofBool, hconf, hpos]
  have hliabF : evalArt347UniversalLiability { c with isUnitOffender := false } = .established := by
    simp [evalArt347UniversalLiability, FactStatus.and, FactStatus.ofBool, hconf, hpos]
  have hliab : evalArt347UniversalLiability c = .established := by
    simp [evalArt347UniversalLiability, FactStatus.and, FactStatus.ofBool, hconf, hpos]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · simp [art347SentencingModel, evalArt347Disposition, hliabT, hliabF]
  · simp [art347SentencingModel, evalArt347Disposition, hliabT, hliabF]
  · simp [art347SentencingModel, evalArt347Disposition, hliabT, hliabF]
  · simp [art347SentencingModel, evalArt347Disposition, hliabT]
  · simp [art347SentencingModel, evalArt347Disposition, hliabF]
  · cases hu : c.usedOrInstigatedMinor <;> cases hs : c.soldToMinor <;>
      simp [art347SentencingModel, evalArt347Disposition, hliab, hu, hs]

/-- 定理 10（第357条第2款非法毒品字面纯度不变性、《解释》第1条第2款定点药企麻精药品成分折算例外与含量极低鉴定守卫定理）：
1. 普通非法毒品在无含量极低掺假异常（或定量鉴定已确证）时，法定有效毫克数严格等于毛重 `grossMg`，对任意两种纯度百分比 `p₁, p₂` 完全不变（`不以纯度折算`）；
2. 国家定点生产企业标准规格麻精药品在无未决掺假异常时，有效毫克数严格按药品中毒品成分含量 `activeMg` 认定（而非药片总毛重 `grossMg`）；
3. 存在含量极低大量掺假嫌疑且定量鉴定尚未确证时，一律阻断机械按毛重升格（返回 `⟨none, true⟩`）。 -/
theorem art357_purity_invariance_and_pharma_anomaly_guard
    (grossMg activeMg p₁ p₂ : Nat)
    (x : DrugPurityVerificationInput) :
    art357PurityCalculationModel.expected
      ⟨grossMg, p₁, false, activeMg, false, .undetermined⟩ = ⟨some grossMg, false⟩ ∧
    art357PurityCalculationModel.expected
      ⟨grossMg, p₁, false, activeMg, false, .undetermined⟩ =
    art357PurityCalculationModel.expected
      ⟨grossMg, p₂, false, activeMg, false, .undetermined⟩ ∧
    art357PurityCalculationModel.expected
      ⟨grossMg, p₁, true, activeMg, false, .undetermined⟩ = ⟨some activeMg, false⟩ ∧
    ((art357PurityCalculationModel.expected x).mechanicalEscalationBlocked = true ↔
      x.ultraLowPurityAdulterationSuspected = true ∧
      x.forensicQuantificationVerified ≠ .established) ∧
    ((art357PurityCalculationModel.expected x).admissibleEffectiveMg = none ↔
      x.ultraLowPurityAdulterationSuspected = true ∧
      x.forensicQuantificationVerified ≠ .established) := by
  refine ⟨rfl, rfl, rfl, ?_, ?_⟩
  · cases ha : x.ultraLowPurityAdulterationSuspected <;>
      cases hf : x.forensicQuantificationVerified <;>
      cases hp : x.isStandardStateEnterprisePharma <;>
      simp [art357PurityCalculationModel, evalDrugPurityRule, ha, hf, hp]
  · cases ha : x.ultraLowPurityAdulterationSuspected <;>
      cases hf : x.forensicQuantificationVerified <;>
      cases hp : x.isStandardStateEnterprisePharma <;>
      simp [art357PurityCalculationModel, evalDrugPurityRule, ha, hf, hp]

/-- 定理 11（第348条 × 《法释〔2016〕8号》第5条非法持有毒品罪入罪底线与三档量刑充要定理）：
在持有确证且排除第347条贩运制毒故意时：
1. 累计单位 `< 600_000_000`（如海洛因 `< 10,000` mg、鸦片 `< 200,000` mg）恒不构成第348条犯罪；
2. 处数量较大基础档（`0–36` 个月 + 罚金）当且仅当 `600_000_000 ≤ units < 3_000_000_000` 且无《解释》第5条加重情形；
3. 处数量较大情节严重档（`36–84` 个月 + 罚金）当且仅当 `600_000_000 ≤ units < 3_000_000_000` 且具备《解释》第5条四项情形之一；
4. 处数量大档（`84` 个月以上或无期徒刑 + 罚金，法定无死刑）当且仅当 `units ≥ 3_000_000_000`（如海洛因 `≥ 50,000` mg）。 -/
theorem art348_illegal_possession_three_band_iff
    (f : Art348PossessionFacts)
    (hpos : f.possessionConfirmed = .established)
    (hno347 : f.noArt347TraffickingIntent = .established) :
    ((art348IllegalPossessionModel.expected f).possessionBand = none ↔
      portfolioEquivalentUnits f.portfolio < relativelyLargeThresholdUnits) ∧
    ((art348IllegalPossessionModel.expected f).possessionBand =
        some .relativelyLargeBasic0To36Months ↔
      relativelyLargeThresholdUnits ≤ portfolioEquivalentUnits f.portfolio ∧
      portfolioEquivalentUnits f.portfolio < largeQuantityThresholdUnits ∧
      f.seriousTrigger = none) ∧
    ((art348IllegalPossessionModel.expected f).possessionBand =
        some .relativelyLargeSerious36To84Months ↔
      relativelyLargeThresholdUnits ≤ portfolioEquivalentUnits f.portfolio ∧
      portfolioEquivalentUnits f.portfolio < largeQuantityThresholdUnits ∧
      f.seriousTrigger.isSome = true) ∧
    ((art348IllegalPossessionModel.expected f).possessionBand =
        some .largeQuantity84MonthsPlusOrLife ↔
      largeQuantityThresholdUnits ≤ portfolioEquivalentUnits f.portfolio) := by
  have hLargeImpRel : ∀ u, largeQuantityThresholdUnits ≤ u → relativelyLargeThresholdUnits ≤ u := by
    intro u hu; unfold largeQuantityThresholdUnits at hu; unfold relativelyLargeThresholdUnits; omega
  refine ⟨?_, ?_, ?_, ?_⟩
  · by_cases hR : relativelyLargeThresholdUnits ≤ portfolioEquivalentUnits f.portfolio <;>
      by_cases hL : largeQuantityThresholdUnits ≤ portfolioEquivalentUnits f.portfolio <;>
      cases hS : f.seriousTrigger <;>
      simp [art348IllegalPossessionModel, evalArt348Disposition,
        FactStatus.and, FactStatus.ofBool, hpos, hno347, hR, hL, hS] <;>
      omega
  · by_cases hR : relativelyLargeThresholdUnits ≤ portfolioEquivalentUnits f.portfolio <;>
      by_cases hL : largeQuantityThresholdUnits ≤ portfolioEquivalentUnits f.portfolio <;>
      cases hS : f.seriousTrigger <;>
      simp [art348IllegalPossessionModel, evalArt348Disposition,
        FactStatus.and, FactStatus.ofBool, hpos, hno347, hR, hL, hS] <;>
      omega
  · by_cases hR : relativelyLargeThresholdUnits ≤ portfolioEquivalentUnits f.portfolio <;>
      by_cases hL : largeQuantityThresholdUnits ≤ portfolioEquivalentUnits f.portfolio <;>
      cases hS : f.seriousTrigger <;>
      simp [art348IllegalPossessionModel, evalArt348Disposition,
        FactStatus.and, FactStatus.ofBool, hpos, hno347, hR, hL, hS] <;>
      omega
  · by_cases hL : largeQuantityThresholdUnits ≤ portfolioEquivalentUnits f.portfolio
    · have hR := hLargeImpRel _ hL
      simp [art348IllegalPossessionModel, evalArt348Disposition,
        FactStatus.and, FactStatus.ofBool, hpos, hno347, hR, hL]
    · by_cases hR : relativelyLargeThresholdUnits ≤ portfolioEquivalentUnits f.portfolio <;>
        cases hS : f.seriousTrigger <;>
        simp [art348IllegalPossessionModel, evalArt348Disposition,
          FactStatus.and, FactStatus.ofBool, hpos, hno347, hR, hL, hS]

/-- 定理 12（第347条对第348条在全正数量谱系上的量刑严格占优定理）：
对任意正数量毒品清单 `p`（`units ≥ 1`）：
1. 在 `[1, 600_000_000)` 少量区间，第347条入罪而第348条出罪；
2. 在 `[600_000_000, 3_000_000_000)` 数量较大区间，第347条最低法定刑（`84` 个月）仍大于或等于第348条情节严重最高刑（`84` 个月），且严格高于第348条基础档最高刑（`36` 个月）；
3. 在 `≥ 3_000_000_000` 数量大区间，第347条有期徒刑起点（`180` 个月）严格高于第348条起点（`84` 个月），且第347条开启死刑与没收财产而第348条最高止于无期徒刑并处罚金。 -/
theorem art347_strictly_dominates_art348_across_all_quantities
    (p : MultiDrugPortfolio)
    (trig : Option Art348PossessionSeriousTrigger)
    (hpos : 1 ≤ portfolioEquivalentUnits p) :
    let d347 := art347SentencingModel.expected
      { coreConduct := .trafficking, conductConfirmed := .established, portfolio := p,
        specialTopPlots := (⟨.negated, none, .negated, .negated, 0, 0, .negated, .negated, .negated⟩ : Art347Para2SpecialPlotFacts), smallSeriousTrigger := none,
        nearThreshold70PctAggravated := false, isUnitOffender := false,
        usedOrInstigatedMinor := false, soldToMinor := false }
    let d348 := art348IllegalPossessionModel.expected
      { possessionConfirmed := .established, noArt347TraffickingIntent := .established,
        portfolio := p, seriousTrigger := trig }
    (relativelyLargeThresholdUnits ≤ portfolioEquivalentUnits p →
      portfolioEquivalentUnits p < largeQuantityThresholdUnits →
      ∃ b347 b348,
        d347.custodialBracket = some b347 ∧
        d348.custodialBracket = some b348 ∧
        (custodialBracketSpec b348).maxFixedMonths ≤ (custodialBracketSpec b347).minMonths) ∧
    (largeQuantityThresholdUnits ≤ portfolioEquivalentUnits p →
      ∃ b347 b348,
        d347.custodialBracket = some b347 ∧
        d348.custodialBracket = some b348 ∧
        (custodialBracketSpec b348).minMonths < (custodialBracketSpec b347).minMonths ∧
        (custodialBracketSpec b347).allowsDeathPenalty = true ∧
        (custodialBracketSpec b348).allowsDeathPenalty = false ∧
        d347.propertyPenalty = some .mandatoryConfiscation ∧
        d348.propertyPenalty = some .mandatoryFine) := by
  have hnoTop : evalArt347NonQuantityTopProng (⟨.negated, none, .negated, .negated, 0, 0, .negated, .negated, .negated⟩ : Art347Para2SpecialPlotFacts) = .negated := rfl
  refine ⟨?_, ?_⟩
  · intro hR hltL
    have hnotL : ¬ (largeQuantityThresholdUnits ≤ portfolioEquivalentUnits p) := Nat.not_le.mpr hltL
    cases trig <;>
      simp [art347SentencingModel, evalArt347Disposition, evalArt347UniversalLiability,
        art348IllegalPossessionModel, evalArt348Disposition, custodialBracketSpec,
        FactStatus.and, FactStatus.ofBool, hpos, hnoTop, hR, hnotL]
  · intro hL
    have hR : relativelyLargeThresholdUnits ≤ portfolioEquivalentUnits p := by
      unfold largeQuantityThresholdUnits at hL; unfold relativelyLargeThresholdUnits; omega
    simp [art347SentencingModel, evalArt347Disposition, evalArt347UniversalLiability,
      art348IllegalPossessionModel, evalArt348Disposition, custodialBracketSpec,
      FactStatus.and, FactStatus.ofBool, hpos, hnoTop, hR, hL]

/-! ## 3. 第349条包庇毒犯与窝藏毒赃、第350条制毒物品四阶梯度、第351条非法种植收获前自动铲除截断与第352条原植物种苗 -/

/-- 《刑法》第349条第1—2款行为人的主体身份分类（普通主体与缉毒人员或者其他国家机关工作人员）。 -/
@[legal_model, legal_non_action] inductive Art349ActorRole where
  | ordinaryPerson
  | antiDrugPersonnel
  | otherStateOrganStaff
  deriving DecidableEq, Repr

@[legal_model] def art349ActorRoles : LegalModel (List Art349ActorRole) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 349, "2"⟩, "缉毒人员或者其他国家机关工作人员掩护、包庇走私、贩卖、运输、制造毒品的犯罪分子的，依照前款的规定从重处罚。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 349, "1"⟩, "包庇走私、贩卖、运输、制造毒品的犯罪分子的，为犯罪分子窝藏、转移、隐瞒毒品或者犯罪所得的财物的，处三年以下有期徒刑、拘役或者管制；情节严重的，处三年以上十年以下有期徒刑。"⟩, .relatedProvision, "第349条第1款一般主体包庇毒犯或窝藏转移隐瞒毒品毒赃。"⟩ ]
     conclusion := "第349条区分一般主体、缉毒人员与其他国家机关工作人员，后两类主体掩护、包庇毒品犯罪分子的依第2款法定从重处罚。"
     scopeNote := "事先通谋的不论主体身份均依第349条第3款以走私、贩卖、运输、制造毒品罪的共犯论处。" },
   [ .ordinaryPerson, .antiDrugPersonnel, .otherStateOrganStaff ]⟩

@[legal_model] def art349ActorRolesMapping :
    LegalModel.EnumerationMapping art349ActorRoles where
  entries := [
      ("为犯罪分子窝藏", [.ordinaryPerson]),
      ("缉毒人员", [.antiDrugPersonnel]),
      ("其他国家机关工作人员", [.otherStateOrganStaff]) ]

private theorem art349ActorRoles_anchor :
    art349ActorRoles.provision = ⟨.registered "cn_08_001", "2024-03-01", 349, "2"⟩ ∧
    art349ActorRoles.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 349, "1"⟩ ] ∧
    art349ActorRoles.expected = [ .ordinaryPerson, .antiDrugPersonnel, .otherStateOrganStaff ] := ⟨rfl, rfl, rfl⟩

/-- 《刑法》第349条第1—3款与《法释〔2016〕8号》第6条第1—3款的四类处断结果。 -/
@[legal_model, legal_non_action] inductive Art349RouteOutcome where
  | accompliceUnderArt347
  | harboringSerious36To120Months
  | harboringBasic0To36Months
  deriving DecidableEq, Repr

@[legal_model] def art349RouteOutcomes : LegalModel (List Art349RouteOutcome) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 349, "1"⟩, "包庇走私、贩卖、运输、制造毒品的犯罪分子的，为犯罪分子窝藏、转移、隐瞒毒品或者犯罪所得的财物的，处三年以下有期徒刑、拘役或者管制；情节严重的，处三年以上十年以下有期徒刑。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 349, "3"⟩, "犯前两款罪，事先通谋的，以走私、贩卖、运输、制造毒品罪的共犯论处。"⟩, .relatedProvision, "第349条第3款事先通谋以走私、贩卖、运输、制造毒品罪的共犯论处。"⟩ ]
     conclusion := "第349条案件依次分流为第347条毒品共犯（事先通谋）、情节严重档（36–120个月）与基础档（0–36个月，其中符合解释第6条第3款的近亲属初犯可免予刑事处罚）。"
     scopeNote := "第349条第1款法定刑未配置附加罚金，犯罪所得及违禁品依总则第64条追缴或没收。" },
   [ .accompliceUnderArt347, .harboringSerious36To120Months, .harboringBasic0To36Months ]⟩

@[legal_model] def art349RouteOutcomesMapping :
    LegalModel.EnumerationMapping art349RouteOutcomes where
  entries := [
      ("毒品罪的共犯论处", [.accompliceUnderArt347]),
      ("三年以上十年以下有期徒刑", [.harboringSerious36To120Months]),
      ("三年以下有期徒刑、拘役", [.harboringBasic0To36Months]) ]

private theorem art349RouteOutcomes_anchor :
    art349RouteOutcomes.provision = ⟨.registered "cn_08_001", "2024-03-01", 349, "1"⟩ ∧
    art349RouteOutcomes.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 349, "3"⟩ ] ∧
    art349RouteOutcomes.expected = [ .accompliceUnderArt347, .harboringSerious36To120Months, .harboringBasic0To36Months ] := ⟨rfl, rfl, rfl⟩

/-- 《法释〔2016〕8号》第6条第2款第2项窝藏、转移、隐瞒毒赃“情节严重”的五万元法定价值线（`5,000,000` 分，`1 元 = 100 分`）。 -/
@[legal_model] def art349SeriousProceedsThresholdFen : Nat := 5_000_000

/-- 《刑法》第349条联读《法释〔2016〕8号》第6条第1—3款案件事实输入。 -/
@[legal_model] structure Art349HarboringFacts where
  harboringOrConcealingConfirmed : FactStatus
  priorConspiracyWithPrincipal : FactStatus
  actorRole : Art349ActorRole
  harboredPrincipalWarrants180MonthsPlus : Bool
  concealedDrugsPortfolio : MultiDrugPortfolio
  concealedProceedsValueFen : Nat
  multiplePrincipalsOrRepeatedHarboring : Bool
  seriouslyObstructedJudicialPursuit : Bool
  otherSeriousHarboringPlot : Bool
  principalIsCloseRelative : Bool
  confessedRepentedAndRestituted : Bool
  firstOrOccasionalOffenderMinorPlot : Bool
  deriving DecidableEq, Repr

/-- 《刑法》第349条处断输出：刑事责任、分流结果、主刑幅度、第2款公职人员法定从重标记及《解释》第6条第3款近亲属免罚资格。 -/
@[legal_model] structure Art349Disposition where
  criminalLiability : FactStatus
  routeOutcome : Option Art349RouteOutcome
  custodialBracket : Option NarcoticsCustodialBracket
  antiDrugOrStateStaffHeavyPunishment : Bool
  closeRelativePenaltyExemptionEligible : Bool
  deriving DecidableEq, Repr

/-- 判定《法释〔2016〕8号》第6条第1—2款是否构成第349条第1款“情节严重”。 -/
@[legal_model] def isArt349SeriousUnderJiArt6 (f : Art349HarboringFacts) : Bool :=
  f.harboredPrincipalWarrants180MonthsPlus ||
  decide (largeQuantityThresholdUnits ≤ portfolioEquivalentUnits f.concealedDrugsPortfolio) ||
  decide (art349SeriousProceedsThresholdFen ≤ f.concealedProceedsValueFen) ||
  f.multiplePrincipalsOrRepeatedHarboring ||
  f.seriouslyObstructedJudicialPursuit ||
  f.otherSeriousHarboringPlot

/-- 依《刑法》第349条第1—3款与《解释》第6条第1—3款核定包庇毒品犯罪分子、窝藏毒赃处断。 -/
@[legal_model] def evalArt349Disposition (f : Art349HarboringFacts) : Art349Disposition :=
  if f.harboringOrConcealingConfirmed != .established then
    ⟨f.harboringOrConcealingConfirmed, none, none, false, false⟩
  else if f.priorConspiracyWithPrincipal == .established then
    ⟨.established, some .accompliceUnderArt347, none, false, false⟩
  else if f.priorConspiracyWithPrincipal == .undetermined then
    ⟨.undetermined, none, none, false, false⟩
  else
    let isOfficial := f.actorRole != .ordinaryPerson
    let serious := isArt349SeriousUnderJiArt6 f
    if serious then
      ⟨.established, some .harboringSerious36To120Months, some .threeToTenYearsFixed, isOfficial, false⟩
    else
      let exempt :=
        !isOfficial &&
        f.principalIsCloseRelative &&
        f.confessedRepentedAndRestituted &&
        f.firstOrOccasionalOffenderMinorPlot
      ⟨.established, some .harboringBasic0To36Months,
       some .upToThreeYearsDetentionOrSurveillance, isOfficial, exempt⟩

/-- 《刑法》第349条第1—3款联读《法释〔2016〕8号》第6条第1—3款的事先通谋转共犯、毒赃5万元升档、缉毒公职从重与近亲属免罚模型。 -/
@[legal_model] def art349HarboringModel : LegalModel (Art349HarboringFacts → Art349Disposition) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 349, "1"⟩, "包庇走私、贩卖、运输、制造毒品的犯罪分子的，为犯罪分子窝藏、转移、隐瞒毒品或者犯罪所得的财物的，处三年以下有期徒刑、拘役或者管制；情节严重的，处三年以上十年以下有期徒刑。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 349, "2"⟩, "缉毒人员或者其他国家机关工作人员掩护、包庇走私、贩卖、运输、制造毒品的犯罪分子的，依照前款的规定从重处罚。"⟩, .relatedProvision, "第349条第2款缉毒人员或者其他国家机关工作人员掩护、包庇从重处罚。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 349, "3"⟩, "犯前两款罪，事先通谋的，以走私、贩卖、运输、制造毒品罪的共犯论处。"⟩, .relatedProvision, "第349条第3款事先通谋以走私、贩卖、运输、制造毒品罪的共犯论处。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩, "本法所称以上、以下、以内，包括本数。"⟩, .relatedProvision, "第99条以上、以下、以内包括本数。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 6, "1"⟩, "包庇走私、贩卖、运输、制造毒品的犯罪分子，具有下列情形之一的，应当认定为刑法第三百四十九条第一款规定的“情节严重”：\n（一）被包庇的犯罪分子依法应当判处十五年有期徒刑以上刑罚的；\n（二）包庇多名或者多次包庇走私、贩卖、运输、制造毒品的犯罪分子的；\n（三）严重妨害司法机关对被包庇的犯罪分子实施的毒品犯罪进行追究的；\n（四）其他情节严重的情形。"⟩, .relatedProvision, "《法释〔2016〕8号》第6条第1款包庇毒品犯罪分子情节严重四项标准。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 6, "2"⟩, "为走私、贩卖、运输、制造毒品的犯罪分子窝藏、转移、隐瞒毒品或者毒品犯罪所得的财物，具有下列情形之一的，应当认定为刑法第三百四十九条第一款规定的“情节严重”：\n（一）为犯罪分子窝藏、转移、隐瞒毒品达到刑法第三百四十七条第二款第一项或者本解释第一条第一款规定的“数量大”标准的；\n（二）为犯罪分子窝藏、转移、隐瞒毒品犯罪所得的财物价值达到五万元以上的；\n（三）为多人或者多次为他人窝藏、转移、隐瞒毒品或者毒品犯罪所得的财物的；\n（四）严重妨害司法机关对该犯罪分子实施的毒品犯罪进行追究的；\n（五）其他情节严重的情形。"⟩, .relatedProvision, "《法释〔2016〕8号》第6条第2款窝藏毒品达数量大或毒赃达五万元以上等情节严重标准。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 6, "3"⟩, "包庇走私、贩卖、运输、制造毒品的近亲属，或者为其窝藏、转移、隐瞒毒品或者毒品犯罪所得的财物，不具有本条前两款规定的“情节严重”情形，归案后认罪、悔罪、积极退赃，且系初犯、偶犯，犯罪情节轻微不需要判处刑罚的，可以免予刑事处罚。"⟩, .relatedProvision, "《法释〔2016〕8号》第6条第3款近亲属初犯认罪退赃且无情节严重可免予刑事处罚。"⟩ ]
     conclusion := "事先通谋优先转入第347条共犯；无事先通谋时按被包庇对象法定刑≥15年、窝藏毒品达数量大或毒赃≥5,000,000分（5万元）等区分0–36个月与36–120个月两档，缉毒及国家机关人员一律从重并排除近亲属免罚。"
     scopeNote := "事先通谋事实处于待查明状态（undetermined）时不作第349条单独定罪结论。" },
   evalArt349Disposition⟩

private theorem art349HarboringModel_anchor :
    art349HarboringModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 349, "1"⟩ ∧
    art349HarboringModel.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 349, "2"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 349, "3"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 6, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 6, "2"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 6, "3"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 13（第349条事先通谋共犯优先、毒赃 `5,000,000` 分精确升档、缉毒公职法定从重与近亲属免罚充要定理）：
在包庇或窝藏行为确证下：
1. 事先通谋确证时恒以第347条共犯论处（`routeOutcome = some .accompliceUnderArt347`）；
2. 事先通谋否定（`.negated`）时，升入 `36–120` 个月“情节严重”档当且仅当满足《解释》第6条第1—2款六项条件之一（含窝藏毒赃 `4,999,999` 分与 `5,000,000` 分紧邻边界）；
3. 缉毒人员或其他国家机关工作人员在无事先通谋的独立构罪区间恒触发法定从重且恒排除近亲属免罚；
4. 近亲属免予刑事处罚资格成立当且仅当无事先通谋、属普通主体、不具情节严重，且近亲属关系、认罪悔罪退赃、初犯偶犯情节轻微三项全部齐备。 -/
theorem art349_harboring_trichotomy_and_proceeds_50k_boundary
    (f : Art349HarboringFacts)
    (hact : f.harboringOrConcealingConfirmed = .established) :
    (f.priorConspiracyWithPrincipal = .established →
      (art349HarboringModel.expected f).routeOutcome = some .accompliceUnderArt347) ∧
    (f.priorConspiracyWithPrincipal = .negated →
      ((art349HarboringModel.expected f).routeOutcome = some .harboringSerious36To120Months ↔
        (f.harboredPrincipalWarrants180MonthsPlus = true ∨
         largeQuantityThresholdUnits ≤ portfolioEquivalentUnits f.concealedDrugsPortfolio ∨
         art349SeriousProceedsThresholdFen ≤ f.concealedProceedsValueFen ∨
         f.multiplePrincipalsOrRepeatedHarboring = true ∨
         f.seriouslyObstructedJudicialPursuit = true ∨
         f.otherSeriousHarboringPlot = true))) ∧
    (f.priorConspiracyWithPrincipal = .negated →
      ((art349HarboringModel.expected f).antiDrugOrStateStaffHeavyPunishment = true ↔
        f.actorRole ≠ .ordinaryPerson)) ∧
    (f.priorConspiracyWithPrincipal = .negated →
      ((art349HarboringModel.expected f).closeRelativePenaltyExemptionEligible = true ↔
        f.actorRole = .ordinaryPerson ∧
        isArt349SeriousUnderJiArt6 f = false ∧
        f.principalIsCloseRelative = true ∧
        f.confessedRepentedAndRestituted = true ∧
        f.firstOrOccasionalOffenderMinorPlot = true)) ∧
    (art349HarboringModel.expected
      { harboringOrConcealingConfirmed := .established, priorConspiracyWithPrincipal := .negated,
        actorRole := .ordinaryPerson, harboredPrincipalWarrants180MonthsPlus := false,
        concealedDrugsPortfolio := ⟨[⟨.heroin, 49_999, true⟩], []⟩, concealedProceedsValueFen := 4_999_999,
        multiplePrincipalsOrRepeatedHarboring := false, seriouslyObstructedJudicialPursuit := false,
        otherSeriousHarboringPlot := false, principalIsCloseRelative := false,
        confessedRepentedAndRestituted := false, firstOrOccasionalOffenderMinorPlot := false }).routeOutcome =
      some .harboringBasic0To36Months ∧
    (art349HarboringModel.expected
      { harboringOrConcealingConfirmed := .established, priorConspiracyWithPrincipal := .negated,
        actorRole := .ordinaryPerson, harboredPrincipalWarrants180MonthsPlus := false,
        concealedDrugsPortfolio := ⟨[⟨.heroin, 50_000, true⟩], []⟩, concealedProceedsValueFen := 0,
        multiplePrincipalsOrRepeatedHarboring := false, seriouslyObstructedJudicialPursuit := false,
        otherSeriousHarboringPlot := false, principalIsCloseRelative := false,
        confessedRepentedAndRestituted := false, firstOrOccasionalOffenderMinorPlot := false }).routeOutcome =
      some .harboringSerious36To120Months ∧
    (art349HarboringModel.expected
      { harboringOrConcealingConfirmed := .established, priorConspiracyWithPrincipal := .negated,
        actorRole := .ordinaryPerson, harboredPrincipalWarrants180MonthsPlus := false,
        concealedDrugsPortfolio := ⟨[], []⟩, concealedProceedsValueFen := 5_000_000,
        multiplePrincipalsOrRepeatedHarboring := false, seriouslyObstructedJudicialPursuit := false,
        otherSeriousHarboringPlot := false, principalIsCloseRelative := false,
        confessedRepentedAndRestituted := false, firstOrOccasionalOffenderMinorPlot := false }).routeOutcome =
      some .harboringSerious36To120Months := by
  refine ⟨?_, ?_, ?_, ?_, by decide, by decide, by decide⟩
  · intro hp
    simp [art349HarboringModel, evalArt349Disposition, hact, hp]
  · intro hp
    cases h1 : f.harboredPrincipalWarrants180MonthsPlus <;>
      by_cases h2 : largeQuantityThresholdUnits ≤ portfolioEquivalentUnits f.concealedDrugsPortfolio <;>
      by_cases h3 : art349SeriousProceedsThresholdFen ≤ f.concealedProceedsValueFen <;>
      cases h4 : f.multiplePrincipalsOrRepeatedHarboring <;>
      cases h5 : f.seriouslyObstructedJudicialPursuit <;>
      cases h6 : f.otherSeriousHarboringPlot <;>
      simp [art349HarboringModel, evalArt349Disposition, isArt349SeriousUnderJiArt6,
        hact, hp, h1, h2, h3, h4, h5, h6]
  · intro hp
    cases hr : f.actorRole <;> cases hs : isArt349SeriousUnderJiArt6 f <;>
      simp [art349HarboringModel, evalArt349Disposition, hact, hp, hr, hs]
  · intro hp
    cases hr : f.actorRole <;>
      cases hs : isArt349SeriousUnderJiArt6 f <;>
      cases hrel : f.principalIsCloseRelative <;>
      cases hrep : f.confessedRepentedAndRestituted <;>
      cases hfirst : f.firstOrOccasionalOffenderMinorPlot <;>
      simp [art349HarboringModel, evalArt349Disposition, hact, hp, hr, hs, hrel, hrep, hfirst]

/-- 《法释〔2016〕8号》第7条第1款按基准入罪克重划分的七档制毒物品（易制毒化学品）目录。 -/
@[legal_model, legal_non_action] inductive PrecursorChemicalSchedule where
  | ephedrineTier1kg
  | phenylpropanoneOrHydroxylamineTier2kg
  | norephedrineOrChlorophenylTier4kg
  | aceticAnhydrideTier10kg
  | safroleOrPhenylaceticAcidTier20kg
  | trichloromethaneOrEtherTier50kg
  | tolueneAcetoneOrAcidTier100kg
  deriving DecidableEq, Repr

@[legal_model] def precursorChemicalSchedules : LegalModel (List PrecursorChemicalSchedule) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 7, "1"⟩, "违反国家规定，非法生产、买卖、运输制毒物品、走私制毒物品，达到下列数量标准的，应当认定为刑法第三百五十条第一款规定的“情节较重”：\n（一）麻黄碱（麻黄素）、伪麻黄碱（伪麻黄素）、消旋麻黄碱（消旋麻黄素）一千克以上不满五千克；\n（二）1-苯基-2-丙酮、1-苯基-2-溴-1-丙酮、3，4-亚甲基二氧苯基-2-丙酮、羟亚胺二千克以上不满十千克；\n（三）3-氧-2-苯基丁腈、邻氯苯基环戊酮、去甲麻黄碱（去甲麻黄素）、甲基麻黄碱（甲基麻黄素）四千克以上不满二十千克；\n（四）醋酸酐十千克以上不满五十千克；\n（五）麻黄浸膏、麻黄浸膏粉、胡椒醛、黄樟素、黄樟油、异黄樟素、麦角酸、麦角胺、麦角新碱、苯乙酸二十千克以上不满一百千克；\n（六）N-乙酰邻氨基苯酸、邻氨基苯甲酸、三氯甲烷、乙醚、哌啶五十千克以上不满二百五十千克；\n（七）甲苯、丙酮、甲基乙基酮、高锰酸钾、硫酸、盐酸一百千克以上不满五百千克；\n（八）其他制毒物品数量相当的。"⟩
     methods := [.literal, .systematic]
     supporting := []
     conclusion := "《法释〔2016〕8号》第7条第1款将制毒物品按1千克、2千克、4千克、10千克、20千克、50千克、100千克七级最低入罪克重建立统一五倍上限阶梯。"
     scopeNote := "每档最高数量标准恰为最低入罪标准的5倍（第8条第1款），情节特别严重线恰为最低标准的25倍（最高标准的5倍，第8条第2款）。" },
   [ .ephedrineTier1kg, .phenylpropanoneOrHydroxylamineTier2kg, .norephedrineOrChlorophenylTier4kg, .aceticAnhydrideTier10kg, .safroleOrPhenylaceticAcidTier20kg, .trichloromethaneOrEtherTier50kg, .tolueneAcetoneOrAcidTier100kg ]⟩

@[legal_model] def precursorChemicalSchedulesMapping :
    LegalModel.EnumerationMapping precursorChemicalSchedules where
  entries := [
      ("麻黄碱", [.ephedrineTier1kg]),
      ("羟亚胺", [.phenylpropanoneOrHydroxylamineTier2kg]),
      ("邻氯苯基环戊酮", [.norephedrineOrChlorophenylTier4kg]),
      ("醋酸酐", [.aceticAnhydrideTier10kg]),
      ("苯乙酸", [.safroleOrPhenylaceticAcidTier20kg]),
      ("三氯甲烷", [.trichloromethaneOrEtherTier50kg]),
      ("高锰酸钾", [.tolueneAcetoneOrAcidTier100kg]) ]

private theorem precursorChemicalSchedules_anchor :
    precursorChemicalSchedules.provision = ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 7, "1"⟩ ∧
    precursorChemicalSchedules.supporting.map (·.provision) = [] ∧
    precursorChemicalSchedules.expected = [ .ephedrineTier1kg, .phenylpropanoneOrHydroxylamineTier2kg, .norephedrineOrChlorophenylTier4kg, .aceticAnhydrideTier10kg, .safroleOrPhenylaceticAcidTier20kg, .trichloromethaneOrEtherTier50kg, .tolueneAcetoneOrAcidTier100kg ] := ⟨rfl, rfl, rfl⟩

/-- 《法释〔2016〕8号》第7条第2款第1—7项制毒物品犯罪的法定加重情节（注意第1—2项前科罚史与第3—6项行为身份加重在第8条升档中的非对称效力！）。 -/
@[legal_model, legal_non_action] inductive PrecursorAggravatingFactor where
  | priorPrecursorCriminalPunishment
  | adminPenaltyWithinTwoYears
  | fivePersonsMultipleTimesOrSites
  | usedOrInstigatedMinor
  | stateFunctionaryOffender
  | disruptedProductionOrLivingOrder
  | otherHeavierPrecursorPlot
  deriving DecidableEq, Repr

@[legal_model] def precursorAggravatingFactors : LegalModel (List PrecursorAggravatingFactor) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 7, "2"⟩, "违反国家规定，非法生产、买卖、运输制毒物品、走私制毒物品，达到前款规定的数量标准最低值的百分之五十，且具有下列情形之一的，应当认定为刑法第三百五十条第一款规定的“情节较重”：\n（一）曾因非法生产、买卖、运输制毒物品、走私制毒物品受过刑事处罚的；\n（二）二年内曾因非法生产、买卖、运输制毒物品、走私制毒物品受过行政处罚的；\n（三）一次组织五人以上或者多次非法生产、买卖、运输制毒物品、走私制毒物品，或者在多个地点非法生产制毒物品的；\n（四）利用、教唆未成年人非法生产、买卖、运输制毒物品、走私制毒物品的；\n（五）国家工作人员非法生产、买卖、运输制毒物品、走私制毒物品的；\n（六）严重影响群众正常生产、生活秩序的；\n（七）其他情节较重的情形。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 8, "1"⟩, "违反国家规定，非法生产、买卖、运输制毒物品、走私制毒物品，具有下列情形之一的，应当认定为刑法第三百五十条第一款规定的“情节严重”：\n（一）制毒物品数量在本解释第七条第一款规定的最高数量标准以上，不满最高数量标准五倍的；\n（二）达到本解释第七条第一款规定的数量标准，且具有本解释第七条第二款第三项至第六项规定的情形之一的；\n（三）其他情节严重的情形。"⟩, .relatedProvision, "第8条第1款第2项仅引用第7条第2款第3项至第6项作为1倍数量升入情节严重的事由。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 8, "2"⟩, "违反国家规定，非法生产、买卖、运输制毒物品、走私制毒物品，具有下列情形之一的，应当认定为刑法第三百五十条第一款规定的“情节特别严重”：\n（一）制毒物品数量在本解释第七条第一款规定的最高数量标准五倍以上的；\n（二）达到前款第一项规定的数量标准，且具有本解释第七条第二款第三项至第六项规定的情形之一的；\n（三）其他情节特别严重的情形。"⟩, .relatedProvision, "第8条第2款第2项仅引用第7条第2款第3项至第6项作为5倍数量升入情节特别严重的事由。"⟩ ]
     conclusion := "第7条第2款第1—2项（刑事处罚前科、二年内行政处罚）仅激活50%半量入罪（情节较重），而第3—6项（五人以上/多次/多地、利用教唆未成年人、国家工作人员、严重影响生产生活秩序）同时兼具50%入罪、1倍升情节严重、5倍升情节特别严重的三阶跳档效力。"
     scopeNote := "第7项其他情节较重情形仅作用于第7条第2款入罪层。" },
   [ .priorPrecursorCriminalPunishment, .adminPenaltyWithinTwoYears, .fivePersonsMultipleTimesOrSites, .usedOrInstigatedMinor, .stateFunctionaryOffender, .disruptedProductionOrLivingOrder, .otherHeavierPrecursorPlot ]⟩

@[legal_model] def precursorAggravatingFactorsMapping :
    LegalModel.EnumerationMapping precursorAggravatingFactors where
  entries := [
      ("受过刑事处罚", [.priorPrecursorCriminalPunishment]),
      ("受过行政处罚", [.adminPenaltyWithinTwoYears]),
      ("一次组织五人以上", [.fivePersonsMultipleTimesOrSites]),
      ("利用、教唆未成年人非法生产", [.usedOrInstigatedMinor]),
      ("国家工作人员非法生产", [.stateFunctionaryOffender]),
      ("正常生产、生活秩序", [.disruptedProductionOrLivingOrder]),
      ("其他情节较重的情形", [.otherHeavierPrecursorPlot]) ]

private theorem precursorAggravatingFactors_anchor :
    precursorAggravatingFactors.provision = ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 7, "2"⟩ ∧
    precursorAggravatingFactors.supporting.map (·.provision) = [
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 8, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 8, "2"⟩ ] ∧
    precursorAggravatingFactors.expected = [ .priorPrecursorCriminalPunishment, .adminPenaltyWithinTwoYears, .fivePersonsMultipleTimesOrSites, .usedOrInstigatedMinor, .stateFunctionaryOffender, .disruptedProductionOrLivingOrder, .otherHeavierPrecursorPlot ] := ⟨rfl, rfl, rfl⟩

/-- 《刑法》第350条第1—2款与《法释〔2016〕8号》第7—8条的五类处断结果（合法生产生活出罪、未达标不构罪、三档制毒物品罪及转制造毒品罪共犯）。 -/
@[legal_model, legal_non_action] inductive Art350PrecursorOutcome where
  | heavier0To36Months
  | serious36To84Months
  | especiallySerious84To180Months
  | manufacturingAccompliceArt347
  deriving DecidableEq, Repr

@[legal_model] def art350PrecursorOutcomes : LegalModel (List Art350PrecursorOutcome) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 350, "1"⟩, "违反国家规定，非法生产、买卖、运输醋酸酐、乙醚、三氯甲烷或者其他用于制造毒品的原料、配剂，或者携带上述物品进出境，情节较重的，处三年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金；情节特别严重的，处七年以上有期徒刑，并处罚金或者没收财产。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 350, "2"⟩, "明知他人制造毒品而为其生产、买卖、运输前款规定的物品的，以制造毒品罪的共犯论处。"⟩, .relatedProvision, "第350条第2款明知他人制造毒品而为其生产、买卖、运输前款物品的以制造毒品罪的共犯论处。"⟩ ]
     conclusion := "第350条区分明知他人制造毒品转制造毒品罪共犯，以及独立制毒物品罪的情节较重（0–36个月）、情节严重（36–84个月）、情节特别严重（84–180个月）三档法定刑。"
     scopeNote := "《解释》第7条第3款合法生产、生活需要及未达标情形由 `Option Art350PrecursorOutcome` 的 `none` 表示出罪。" },
   [ .heavier0To36Months, .serious36To84Months, .especiallySerious84To180Months, .manufacturingAccompliceArt347 ]⟩

@[legal_model] def art350PrecursorOutcomesMapping :
    LegalModel.EnumerationMapping art350PrecursorOutcomes where
  entries := [
      ("三年以下有期徒刑、拘役", [.heavier0To36Months]),
      ("三年以上七年以下有期徒刑", [.serious36To84Months]),
      ("处七年以上有期徒刑", [.especiallySerious84To180Months]),
      ("制造毒品罪的共犯论处", [.manufacturingAccompliceArt347]) ]

private theorem art350PrecursorOutcomes_anchor :
    art350PrecursorOutcomes.provision = ⟨.registered "cn_08_001", "2024-03-01", 350, "1"⟩ ∧
    art350PrecursorOutcomes.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 350, "2"⟩ ] ∧
    art350PrecursorOutcomes.expected = [ .heavier0To36Months, .serious36To84Months, .especiallySerious84To180Months, .manufacturingAccompliceArt347 ] := ⟨rfl, rfl, rfl⟩

/-- 七档制毒物品《解释》第7条第1款“情节较重”最低入罪克重（单位：克，`1 千克 = 1,000 克`）。 -/
@[legal_model] def precursorBaseThresholdGrams : PrecursorChemicalSchedule → Nat
  | .ephedrineTier1kg => 1_000
  | .phenylpropanoneOrHydroxylamineTier2kg => 2_000
  | .norephedrineOrChlorophenylTier4kg => 4_000
  | .aceticAnhydrideTier10kg => 10_000
  | .safroleOrPhenylaceticAcidTier20kg => 20_000
  | .trichloromethaneOrEtherTier50kg => 50_000
  | .tolueneAcetoneOrAcidTier100kg => 100_000

/-- 判定加重情节是否属于《解释》第7条第2款第3项至第6项（即第8条第1款第2项与第2款第2项明文引用的跨档升级事由）。 -/
@[legal_model] def isArt7Para2Item3To6 : PrecursorAggravatingFactor → Bool
  | .fivePersonsMultipleTimesOrSites => true
  | .usedOrInstigatedMinor => true
  | .stateFunctionaryOffender => true
  | .disruptedProductionOrLivingOrder => true
  | .priorPrecursorCriminalPunishment => false
  | .adminPenaltyWithinTwoYears => false
  | .otherHeavierPrecursorPlot => false

/-- 《刑法》第350条联读《法释〔2016〕8号》第7—8条案件事实输入。 -/
@[legal_model] structure Art350PrecursorFacts where
  violatedStateRegulationActConfirmed : FactStatus
  schedule : PrecursorChemicalSchedule
  quantityGrams : Nat
  genuinelyForLawfulProductionOrLiving : Bool
  knewRecipientManufacturingDrugs : Bool
  aggravatingFactor : Option PrecursorAggravatingFactor
  otherSeriousArt8Para1 : Bool
  otherEspeciallySeriousArt8Para2 : Bool
  isUnitOffender : Bool
  deriving DecidableEq, Repr

/-- 《刑法》第350条处断输出。 -/
@[legal_model] structure Art350Disposition where
  criminalLiability : FactStatus
  outcome : Option Art350PrecursorOutcome
  custodialBracket : Option NarcoticsCustodialBracket
  propertyPenalty : Option NarcoticsPropertyPenalty
  unitDualPunishment : Bool
  deriving DecidableEq, Repr

/-- 依《刑法》第350条第1—3款与《解释》第7—8条核定制毒物品犯罪四阶梯度（以 `2 * grams ≥ base` 零除法判定50%门槛）。 -/
@[legal_model] def evalArt350Disposition (f : Art350PrecursorFacts) : Art350Disposition :=
  if f.violatedStateRegulationActConfirmed != .established then
    ⟨f.violatedStateRegulationActConfirmed, none, none, none, false⟩
  else if f.knewRecipientManufacturingDrugs then
    ⟨.established, some .manufacturingAccompliceArt347, none, none, f.isUnitOffender⟩
  else if f.genuinelyForLawfulProductionOrLiving then
    ⟨.negated, none, none, none, false⟩
  else
    let base := precursorBaseThresholdGrams f.schedule
    let maxStd := 5 * base
    let fiveFoldMax := 25 * base
    let hasItem3To6 :=
      match f.aggravatingFactor with
      | some a => isArt7Para2Item3To6 a
      | none => false
    if fiveFoldMax ≤ f.quantityGrams ||
        (maxStd ≤ f.quantityGrams && (hasItem3To6 || f.otherEspeciallySeriousArt8Para2)) then
      ⟨.established, some .especiallySerious84To180Months,
       some .sevenToFifteenYearsFixed, some .fineOrConfiscation, f.isUnitOffender⟩
    else if maxStd ≤ f.quantityGrams ||
        (base ≤ f.quantityGrams && (hasItem3To6 || f.otherSeriousArt8Para1)) then
      ⟨.established, some .serious36To84Months,
       some .threeToSevenYearsFixed, some .mandatoryFine, f.isUnitOffender⟩
    else if base ≤ f.quantityGrams ||
        (base ≤ 2 * f.quantityGrams && f.aggravatingFactor.isSome) then
      ⟨.established, some .heavier0To36Months,
       some .upToThreeYearsDetentionOrSurveillance, some .mandatoryFine, f.isUnitOffender⟩
    else
      ⟨.negated, none, none, none, false⟩

/-- 《刑法》第350条第1—3款联读《法释〔2016〕8号》第7—8条的制毒物品四阶克重梯度、合法生产生活出罪与明知制毒转共犯模型。 -/
@[legal_model] def art350PrecursorModel : LegalModel (Art350PrecursorFacts → Art350Disposition) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 350, "1"⟩, "违反国家规定，非法生产、买卖、运输醋酸酐、乙醚、三氯甲烷或者其他用于制造毒品的原料、配剂，或者携带上述物品进出境，情节较重的，处三年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金；情节特别严重的，处七年以上有期徒刑，并处罚金或者没收财产。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 350, "2"⟩, "明知他人制造毒品而为其生产、买卖、运输前款规定的物品的，以制造毒品罪的共犯论处。"⟩, .relatedProvision, "第350条第2款明知他人制造毒品而提供制毒物品的以制造毒品罪的共犯论处。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 350, "3"⟩, "单位犯前两款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照前两款的规定处罚。"⟩, .relatedProvision, "第350条第3款单位犯前两款罪双罚制。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩, "本法所称以上、以下、以内，包括本数。"⟩, .relatedProvision, "第99条以上、以下、以内包括本数。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 7, "1"⟩, "违反国家规定，非法生产、买卖、运输制毒物品、走私制毒物品，达到下列数量标准的，应当认定为刑法第三百五十条第一款规定的“情节较重”：\n（一）麻黄碱（麻黄素）、伪麻黄碱（伪麻黄素）、消旋麻黄碱（消旋麻黄素）一千克以上不满五千克；\n（二）1-苯基-2-丙酮、1-苯基-2-溴-1-丙酮、3，4-亚甲基二氧苯基-2-丙酮、羟亚胺二千克以上不满十千克；\n（三）3-氧-2-苯基丁腈、邻氯苯基环戊酮、去甲麻黄碱（去甲麻黄素）、甲基麻黄碱（甲基麻黄素）四千克以上不满二十千克；\n（四）醋酸酐十千克以上不满五十千克；\n（五）麻黄浸膏、麻黄浸膏粉、胡椒醛、黄樟素、黄樟油、异黄樟素、麦角酸、麦角胺、麦角新碱、苯乙酸二十千克以上不满一百千克；\n（六）N-乙酰邻氨基苯酸、邻氨基苯甲酸、三氯甲烷、乙醚、哌啶五十千克以上不满二百五十千克；\n（七）甲苯、丙酮、甲基乙基酮、高锰酸钾、硫酸、盐酸一百千克以上不满五百千克；\n（八）其他制毒物品数量相当的。"⟩, .relatedProvision, "《法释〔2016〕8号》第7条第1款七档制毒物品情节较重数量标准。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 7, "2"⟩, "违反国家规定，非法生产、买卖、运输制毒物品、走私制毒物品，达到前款规定的数量标准最低值的百分之五十，且具有下列情形之一的，应当认定为刑法第三百五十条第一款规定的“情节较重”：\n（一）曾因非法生产、买卖、运输制毒物品、走私制毒物品受过刑事处罚的；\n（二）二年内曾因非法生产、买卖、运输制毒物品、走私制毒物品受过行政处罚的；\n（三）一次组织五人以上或者多次非法生产、买卖、运输制毒物品、走私制毒物品，或者在多个地点非法生产制毒物品的；\n（四）利用、教唆未成年人非法生产、买卖、运输制毒物品、走私制毒物品的；\n（五）国家工作人员非法生产、买卖、运输制毒物品、走私制毒物品的；\n（六）严重影响群众正常生产、生活秩序的；\n（七）其他情节较重的情形。"⟩, .relatedProvision, "《法释〔2016〕8号》第7条第2款50%数量叠加七项情形认定情节较重。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 7, "3"⟩, "易制毒化学品生产、经营、购买、运输单位或者个人未办理许可证明或者备案证明，生产、销售、购买、运输易制毒化学品，确实用于合法生产、生活需要的，不以制毒物品犯罪论处。"⟩, .relatedProvision, "《法释〔2016〕8号》第7条第3款未办许可备案但确用于合法生产生活需要不以犯罪论处。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 8, "1"⟩, "违反国家规定，非法生产、买卖、运输制毒物品、走私制毒物品，具有下列情形之一的，应当认定为刑法第三百五十条第一款规定的“情节严重”：\n（一）制毒物品数量在本解释第七条第一款规定的最高数量标准以上，不满最高数量标准五倍的；\n（二）达到本解释第七条第一款规定的数量标准，且具有本解释第七条第二款第三项至第六项规定的情形之一的；\n（三）其他情节严重的情形。"⟩, .relatedProvision, "《法释〔2016〕8号》第8条第1款最高标准以上不满五倍或1倍标准叠加第3至6项认定情节严重。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 8, "2"⟩, "违反国家规定，非法生产、买卖、运输制毒物品、走私制毒物品，具有下列情形之一的，应当认定为刑法第三百五十条第一款规定的“情节特别严重”：\n（一）制毒物品数量在本解释第七条第一款规定的最高数量标准五倍以上的；\n（二）达到前款第一项规定的数量标准，且具有本解释第七条第二款第三项至第六项规定的情形之一的；\n（三）其他情节特别严重的情形。"⟩, .relatedProvision, "《法释〔2016〕8号》第8条第2款最高标准五倍以上或最高标准叠加第3至6项认定情节特别严重。"⟩ ]
     conclusion := "明知他人制造毒品优先按制造毒品罪共犯论处；确用于合法生产生活需要直接出罪；其余按50%（叠加第1—7项）、1×、5×（或1×叠加第3—6项）、25×（或5×叠加第3—6项）精确分流三档法定刑。"
     scopeNote := "单位犯第1款、第2款罪均适用单位判处罚金并追究直接责任人员对应款项刑事责任的双罚规则。" },
   evalArt350Disposition⟩

private theorem art350PrecursorModel_anchor :
    art350PrecursorModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 350, "1"⟩ ∧
    art350PrecursorModel.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 350, "2"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 350, "3"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 7, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 7, "2"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 7, "3"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 8, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 8, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 14（第350条制毒物品合法用途安全港、明知制毒转第347条共犯及第7条第2款第1—2项与第3—6项升档效力非对称定理）：
在违反国家规定行为确证下：
1. 明知他人制造毒品而生产、买卖、运输制毒物品的，不论克重多少均转入第347条制造毒品罪共犯；
2. 无制毒明知但确实用于合法生产、生活需要的（《解释》第7条第3款），不论克重大小一律不以制毒物品犯罪论处（`criminalLiability = .negated`）；
3. 第7条第2款第1—2项（前科/二年内行政处罚）与第3—6项的非对称性：在 `quantityGrams = base`（恰好1倍基准，如 `1,000` 克麻黄碱或 `10,000` 克醋酸酐）时，叠加第1项或第2项仅停留于 `0–36` 个月“情节较重”档，而叠加第3—6项任一情形则跨档升入 `36–84` 个月“情节严重”档！ -/
theorem art350_precursor_four_level_ladder_and_accomplice_routing
    (f : Art350PrecursorFacts)
    (sch : PrecursorChemicalSchedule)
    (hact : f.violatedStateRegulationActConfirmed = .established) :
    (f.knewRecipientManufacturingDrugs = true →
      (art350PrecursorModel.expected f).outcome = some .manufacturingAccompliceArt347) ∧
    (f.knewRecipientManufacturingDrugs = false →
      f.genuinelyForLawfulProductionOrLiving = true →
      (art350PrecursorModel.expected f).criminalLiability = .negated ∧
      (art350PrecursorModel.expected f).outcome = none) ∧
    (art350PrecursorModel.expected
      { violatedStateRegulationActConfirmed := .established, schedule := sch,
        quantityGrams := precursorBaseThresholdGrams sch,
        genuinelyForLawfulProductionOrLiving := false, knewRecipientManufacturingDrugs := false,
        aggravatingFactor := some .priorPrecursorCriminalPunishment,
        otherSeriousArt8Para1 := false, otherEspeciallySeriousArt8Para2 := false,
        isUnitOffender := false }).outcome = some .heavier0To36Months ∧
    (art350PrecursorModel.expected
      { violatedStateRegulationActConfirmed := .established, schedule := sch,
        quantityGrams := precursorBaseThresholdGrams sch,
        genuinelyForLawfulProductionOrLiving := false, knewRecipientManufacturingDrugs := false,
        aggravatingFactor := some .adminPenaltyWithinTwoYears,
        otherSeriousArt8Para1 := false, otherEspeciallySeriousArt8Para2 := false,
        isUnitOffender := false }).outcome = some .heavier0To36Months ∧
    (art350PrecursorModel.expected
      { violatedStateRegulationActConfirmed := .established, schedule := sch,
        quantityGrams := precursorBaseThresholdGrams sch,
        genuinelyForLawfulProductionOrLiving := false, knewRecipientManufacturingDrugs := false,
        aggravatingFactor := some .fivePersonsMultipleTimesOrSites,
        otherSeriousArt8Para1 := false, otherEspeciallySeriousArt8Para2 := false,
        isUnitOffender := false }).outcome = some .serious36To84Months ∧
    (art350PrecursorModel.expected
      { violatedStateRegulationActConfirmed := .established, schedule := sch,
        quantityGrams := 5 * precursorBaseThresholdGrams sch,
        genuinelyForLawfulProductionOrLiving := false, knewRecipientManufacturingDrugs := false,
        aggravatingFactor := some .stateFunctionaryOffender,
        otherSeriousArt8Para1 := false, otherEspeciallySeriousArt8Para2 := false,
        isUnitOffender := false }).outcome = some .especiallySerious84To180Months := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro hk; simp [art350PrecursorModel, evalArt350Disposition, hact, hk]
  · intro hk hl; simp [art350PrecursorModel, evalArt350Disposition, hact, hk, hl]
  · cases sch <;> decide
  · cases sch <;> decide
  · cases sch <;> decide
  · cases sch <;> decide

/-- 定理 15（第350条全部七类制毒物品 `50% / 1× / 5× / 25×` 四阶 `±1` 克紧邻边界与第3款单位双罚定理）：
对全部七档制毒物品 `sch`（从麻黄碱 `500 / 1,000 / 5,000 / 25,000` 克到高锰酸钾等 `50,000 / 100,000 / 500,000 / 2,500,000` 克）：
1. 无加重情节时，`base - 1` 克出罪、`base` 克入 `0–36` 个月、`5 * base - 1` 克留 `0–36` 个月、`5 * base` 克升 `36–84` 个月、`25 * base - 1` 克留 `36–84` 个月、`25 * base` 克升 `84–180` 个月（并处罚金或者没收财产）；
2. 有第7条第2款情节时，`base / 2 - 1` 克出罪、`base / 2` 克（50%最低值）精确入 `0–36` 个月；
3. 单位犯罪在构罪区间恒开启 `unitDualPunishment = true` 且自然人责任档位不变。 -/
theorem art350_precursor_exact_gram_boundaries
    (sch : PrecursorChemicalSchedule) :
    let mkPure (g : Nat) (u : Bool := false) : Art350PrecursorFacts :=
      { violatedStateRegulationActConfirmed := .established, schedule := sch,
        quantityGrams := g, genuinelyForLawfulProductionOrLiving := false,
        knewRecipientManufacturingDrugs := false, aggravatingFactor := none,
        otherSeriousArt8Para1 := false, otherEspeciallySeriousArt8Para2 := false,
        isUnitOffender := u }
    let base := precursorBaseThresholdGrams sch
    (art350PrecursorModel.expected (mkPure (base - 1))).outcome = none ∧
    (art350PrecursorModel.expected (mkPure base)).outcome = some .heavier0To36Months ∧
    (art350PrecursorModel.expected (mkPure (5 * base - 1))).outcome = some .heavier0To36Months ∧
    (art350PrecursorModel.expected (mkPure (5 * base))).outcome = some .serious36To84Months ∧
    (art350PrecursorModel.expected (mkPure (25 * base - 1))).outcome = some .serious36To84Months ∧
    (art350PrecursorModel.expected (mkPure (25 * base))).outcome =
      some .especiallySerious84To180Months ∧
    (art350PrecursorModel.expected (mkPure (25 * base))).propertyPenalty =
      some .fineOrConfiscation ∧
    (art350PrecursorModel.expected
      { mkPure (base / 2 - 1) with aggravatingFactor := some .adminPenaltyWithinTwoYears }).outcome = none ∧
    (art350PrecursorModel.expected
      { mkPure (base / 2) with aggravatingFactor := some .adminPenaltyWithinTwoYears }).outcome =
      some .heavier0To36Months ∧
    (art350PrecursorModel.expected (mkPure base true)).unitDualPunishment = true ∧
    (art350PrecursorModel.expected (mkPure base false)).unitDualPunishment = false := by
  cases sch <;> decide

/-- 《刑法》第351条第1—2款与《法释〔2016〕8号》第9条第1—2款的四类毒品原植物计量维度（出苗株数与尚未出苗播种平方米数）。 -/
@[legal_model, legal_non_action] inductive MotherPlantMeasurementMode where
  | opiumPoppyUngerminatedSqm
  | cannabisPlants
  | cannabisUngerminatedSqm
  deriving DecidableEq, Repr

@[legal_model] def motherPlantMeasurementModes : LegalModel (List MotherPlantMeasurementMode) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 9, "1"⟩, "非法种植毒品原植物，具有下列情形之一的，应当认定为刑法第三百五十一条第一款第一项规定的“数量较大”：\n（一）非法种植大麻五千株以上不满三万株的；\n（二）非法种植罂粟二百平方米以上不满一千二百平方米、大麻二千平方米以上不满一万二千平方米，尚未出苗的；\n（三）非法种植其他毒品原植物数量较大的。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 9, "2"⟩, "非法种植毒品原植物，达到前款规定的最高数量标准的，应当认定为刑法第三百五十一条第二款规定的“数量大”。"⟩, .relatedProvision, "第9条第2款达到前款最高数量标准认定为数量大。"⟩ ]
     conclusion := "《解释》第9条在刑法第351条罂粟株数（500株/3,000株）之外补充大麻株数（5,000株/30,000株）及尚未出苗的罂粟（200/1,200平方米）、大麻（2,000/12,000平方米）面积标准。"
     scopeNote := "全部四类计量标准的数量大阈值均为数量较大起点的精确6倍。" },
   [ .opiumPoppyUngerminatedSqm, .cannabisPlants, .cannabisUngerminatedSqm ]⟩

@[legal_model] def motherPlantMeasurementModesMapping :
    LegalModel.EnumerationMapping motherPlantMeasurementModes where
  entries := [
      ("非法种植罂粟二百平方米以上", [.opiumPoppyUngerminatedSqm]),
      ("非法种植大麻五千株以上", [.cannabisPlants]),
      ("大麻二千平方米以上", [.cannabisUngerminatedSqm]) ]

private theorem motherPlantMeasurementModes_anchor :
    motherPlantMeasurementModes.provision = ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 9, "1"⟩ ∧
    motherPlantMeasurementModes.supporting.map (·.provision) = [
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 9, "2"⟩ ] ∧
    motherPlantMeasurementModes.expected = [ .opiumPoppyUngerminatedSqm, .cannabisPlants, .cannabisUngerminatedSqm ] := ⟨rfl, rfl, rfl⟩

/-- 《刑法》第351条第1款、第3款的铲除方式与态度分类（自动铲除、强制铲除、抗拒铲除）。 -/
@[legal_model, legal_non_action] inductive PlantEradicationMode where
  | mandatoryForcedEradication
  | resistedEradication
  | voluntarySelfEradication
  deriving DecidableEq, Repr

@[legal_model] def plantEradicationModes : LegalModel (List PlantEradicationMode) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 351, "1"⟩, "非法种植罂粟、大麻等毒品原植物的，一律强制铲除。有下列情形之一的，处五年以下有期徒刑、拘役或者管制，并处罚金："⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 351, "1.3"⟩, "（三）抗拒铲除的。"⟩, .relatedProvision, "第351条第1款第3项抗拒铲除入罪。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 351, "3"⟩, "非法种植罂粟或者其他毒品原植物，在收获前自动铲除的，可以免除处罚。"⟩, .relatedProvision, "第351条第3款在收获前自动铲除的可以免除处罚。"⟩ ]
     conclusion := "第351条区分一律强制铲除（行政/司法强制措施）、抗拒铲除（无株数下限入罪事由）与收获前自动铲除（法定免除处罚事由）。"
     scopeNote := "被公安机关发现后被动配合强制铲除或抗拒铲除均不属于“自动铲除”。" },
   [ .mandatoryForcedEradication, .resistedEradication, .voluntarySelfEradication ]⟩

@[legal_model] def plantEradicationModesMapping :
    LegalModel.EnumerationMapping plantEradicationModes where
  entries := [
      ("一律强制铲除", [.mandatoryForcedEradication]),
      ("抗拒铲除", [.resistedEradication]),
      ("自动铲除", [.voluntarySelfEradication]) ]

private theorem plantEradicationModes_anchor :
    plantEradicationModes.provision = ⟨.registered "cn_08_001", "2024-03-01", 351, "1"⟩ ∧
    plantEradicationModes.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 351, "1.3"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 351, "3"⟩ ] ∧
    plantEradicationModes.expected = [ .mandatoryForcedEradication, .resistedEradication, .voluntarySelfEradication ] := ⟨rfl, rfl, rfl⟩

/-- 《刑法》第351条第3款“在收获前自动铲除”的时间节点二分。 -/
@[legal_model, legal_non_action] inductive PlantHarvestStage where
  | beforeHarvest
  | atOrAfterHarvest
  deriving DecidableEq, Repr

@[legal_model] def plantHarvestStages : LegalModel (List PlantHarvestStage) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 351, "3"⟩, "非法种植罂粟或者其他毒品原植物，在收获前自动铲除的，可以免除处罚。"⟩
     methods := [.literal, .systematic]
     supporting := []
     conclusion := "第351条第3款免除处罚严格以“收获前”为法定时间截点；进入收获期割浆采收或收获完毕后再铲除残株的不适用免除处罚。"
     scopeNote := "收获前指开始割取鸦片浆液或采收大麻叶果等毒品原植物产出物之前。" },
   [ .beforeHarvest, .atOrAfterHarvest ]⟩

@[legal_model] def plantHarvestStagesMapping :
    LegalModel.EnumerationMapping plantHarvestStages where
  entries := [
      ("收获前", [.beforeHarvest]),
      ("非法种植罂粟或者其他毒品原植", [.atOrAfterHarvest]) ]

private theorem plantHarvestStages_anchor :
    plantHarvestStages.provision = ⟨.registered "cn_08_001", "2024-03-01", 351, "3"⟩ ∧
    plantHarvestStages.supporting.map (·.provision) = [] ∧
    plantHarvestStages.expected = [ .beforeHarvest, .atOrAfterHarvest ] := ⟨rfl, rfl, rfl⟩

/-- 《刑法》第351条联读《法释〔2016〕8号》第9条非法种植毒品原植物案件事实输入。 -/
@[legal_model] structure Art351PlantationFacts where
  illegalPlantingConfirmed : FactStatus
  opiumPoppyPlants : Nat
  cannabisPlants : Nat
  ungerminatedPoppySqm : Nat
  ungerminatedCannabisSqm : Nat
  otherLargePlantConfirmed : Bool
  otherRelativelyLargePlantConfirmed : Bool
  replantedAfterPoliceHandling : Bool
  eradicationMode : PlantEradicationMode
  harvestStage : PlantHarvestStage
  deriving DecidableEq, Repr

/-- 《刑法》第351条处断输出：强制铲除令、构罪主刑档位、财产刑模式及第3款收获前自动铲除免罚资格。 -/
@[legal_model] structure Art351Disposition where
  mandatoryAdministrativeEradication : Bool
  criminalLiability : FactStatus
  custodialBracket : Option NarcoticsCustodialBracket
  propertyPenalty : Option NarcoticsPropertyPenalty
  para3PenaltyExemptionEligible : Bool
  deriving DecidableEq, Repr

/-- 判定是否达到《刑法》第351条第2款与《解释》第9条第2款“数量大”标准（精确6倍上限）。 -/
@[legal_model] def isArt351LargeQuantity (f : Art351PlantationFacts) : Bool :=
  decide (3_000 ≤ f.opiumPoppyPlants) ||
  decide (30_000 ≤ f.cannabisPlants) ||
  decide (1_200 ≤ f.ungerminatedPoppySqm) ||
  decide (12_000 ≤ f.ungerminatedCannabisSqm) ||
  f.otherLargePlantConfirmed

/-- 判定是否达到《刑法》第351条第1款第1项与《解释》第9条第1款“数量较大”起点标准。 -/
@[legal_model] def isArt351RelativelyLargeQuantity (f : Art351PlantationFacts) : Bool :=
  decide (500 ≤ f.opiumPoppyPlants) ||
  decide (5_000 ≤ f.cannabisPlants) ||
  decide (200 ≤ f.ungerminatedPoppySqm) ||
  decide (2_000 ≤ f.ungerminatedCannabisSqm) ||
  f.otherRelativelyLargePlantConfirmed

/-- 判定是否存在任何正数量种植（触发第351条第1款首句“一律强制铲除”及第1款第2、3项行为入罪前提）。 -/
@[legal_model] def hasAnyPositivePlantation (f : Art351PlantationFacts) : Bool :=
  decide (1 ≤ f.opiumPoppyPlants) ||
  decide (1 ≤ f.cannabisPlants) ||
  decide (1 ≤ f.ungerminatedPoppySqm) ||
  decide (1 ≤ f.ungerminatedCannabisSqm) ||
  f.otherRelativelyLargePlantConfirmed ||
  f.otherLargePlantConfirmed

/-- 依《刑法》第351条第1—3款与《解释》第9条核定非法种植毒品原植物处断结果。 -/
@[legal_model] def evalArt351Disposition (f : Art351PlantationFacts) : Art351Disposition :=
  if f.illegalPlantingConfirmed != .established then
    ⟨false, f.illegalPlantingConfirmed, none, none, false⟩
  else if !hasAnyPositivePlantation f then
    ⟨false, .negated, none, none, false⟩
  else
    let preHarvestVoluntary :=
      f.eradicationMode == .voluntarySelfEradication && f.harvestStage == .beforeHarvest
    if isArt351LargeQuantity f then
      ⟨!preHarvestVoluntary, .established, some .fiveToFifteenYearsFixed,
       some .fineOrConfiscation, preHarvestVoluntary⟩
    else if isArt351RelativelyLargeQuantity f ||
        f.replantedAfterPoliceHandling ||
        f.eradicationMode == .resistedEradication then
      ⟨!preHarvestVoluntary, .established, some .upToFiveYearsDetentionOrSurveillance,
       some .mandatoryFine, preHarvestVoluntary⟩
    else
      ⟨!preHarvestVoluntary, .negated, none, none, false⟩

/-- 《刑法》第351条第1—3款联读《法释〔2016〕8号》第9条第1—2款的非法种植毒品原植物六倍阶梯、强制铲除与收获前自动铲除免罚模型。 -/
@[legal_model] def art351IllegalPlantationModel : LegalModel (Art351PlantationFacts → Art351Disposition) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 351, "1"⟩, "非法种植罂粟、大麻等毒品原植物的，一律强制铲除。有下列情形之一的，处五年以下有期徒刑、拘役或者管制，并处罚金："⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 351, "1.1"⟩, "（一）种植罂粟五百株以上不满三千株或者其他毒品原植物数量较大的；"⟩, .relatedProvision, "第351条第1款第1项种植罂粟五百株以上不满三千株或其他毒品原植物数量较大。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 351, "1.2"⟩, "（二）经公安机关处理后又种植的；"⟩, .relatedProvision, "第351条第1款第2项经公安机关处理后又种植。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 351, "1.3"⟩, "（三）抗拒铲除的。"⟩, .relatedProvision, "第351条第1款第3项抗拒铲除。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 351, "2"⟩, "非法种植罂粟三千株以上或者其他毒品原植物数量大的，处五年以上有期徒刑，并处罚金或者没收财产。"⟩, .relatedProvision, "第351条第2款种植罂粟三千株以上或其他毒品原植物数量大处五年以上有期徒刑。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 351, "3"⟩, "非法种植罂粟或者其他毒品原植物，在收获前自动铲除的，可以免除处罚。"⟩, .relatedProvision, "第351条第3款在收获前自动铲除的可以免除处罚。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩, "本法所称以上、以下、以内，包括本数。"⟩, .relatedProvision, "第99条以上、以下、以内包括本数。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 9, "1"⟩, "非法种植毒品原植物，具有下列情形之一的，应当认定为刑法第三百五十一条第一款第一项规定的“数量较大”：\n（一）非法种植大麻五千株以上不满三万株的；\n（二）非法种植罂粟二百平方米以上不满一千二百平方米、大麻二千平方米以上不满一万二千平方米，尚未出苗的；\n（三）非法种植其他毒品原植物数量较大的。"⟩, .relatedProvision, "《法释〔2016〕8号》第9条第1款大麻五千至三万株及未出苗面积数量较大标准。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 9, "2"⟩, "非法种植毒品原植物，达到前款规定的最高数量标准的，应当认定为刑法第三百五十一条第二款规定的“数量大”。"⟩, .relatedProvision, "《法释〔2016〕8号》第9条第2款达到前款最高数量标准认定数量大。"⟩ ]
     conclusion := "凡非法种植均须铲除；罂粟500/3,000株、大麻5,000/30,000株及未出苗200/1,200、2,000/12,000平方米呈统一1:6阶梯；不足500株但经公安处理后又种或抗拒铲除的仍入0–60个月档；唯收获前自动铲除开启第3款免除处罚资格。"
     scopeNote := "第351条第3款“可以免除处罚”以已构成第1款或第2款犯罪且同时满足“收获前”与“自动铲除”两项法定条件为充要门槛。" },
   evalArt351Disposition⟩

private theorem art351IllegalPlantationModel_anchor :
    art351IllegalPlantationModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 351, "1"⟩ ∧
    art351IllegalPlantationModel.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 351, "1.1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 351, "1.2"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 351, "1.3"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 351, "2"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 351, "3"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 9, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 9, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 16（第351条 × 《解释》第9条罂粟/大麻/未出苗面积统一六倍阈值阶梯与处理后再种、抗拒铲除无株数下限入罪定理）：
1. 罂粟（`499 / 500` 与 `2,999 / 3,000` 株）、大麻（`4,999 / 5,000` 与 `29,999 / 30,000` 株）、未出苗罂粟（`199 / 200` 与 `1,199 / 1,200` 平方米）、未出苗大麻（`1,999 / 2,000` 与 `11,999 / 12,000` 平方米）全部遵循精确 `1 : 6` 跃迁：低1单位不构罪（但仍须强制铲除）、达起点入 `0–60` 个月、达6倍升 `60–180` 个月；
2. 仅种植 `1` 株罂粟，若属经公安机关处理后又种植（第1款第2项）或抗拒铲除（第1款第3项），即入 `0–60` 个月刑事追责！ -/
theorem art351_illegal_plantation_tiers_and_sixfold_ratio :
    let base : Art351PlantationFacts :=
      { illegalPlantingConfirmed := .established, opiumPoppyPlants := 0, cannabisPlants := 0,
        ungerminatedPoppySqm := 0, ungerminatedCannabisSqm := 0,
        otherLargePlantConfirmed := false, otherRelativelyLargePlantConfirmed := false,
        replantedAfterPoliceHandling := false,
        eradicationMode := .mandatoryForcedEradication, harvestStage := .beforeHarvest }
    (art351IllegalPlantationModel.expected { base with opiumPoppyPlants := 499 }).criminalLiability = .negated ∧
    (art351IllegalPlantationModel.expected { base with opiumPoppyPlants := 499 }).mandatoryAdministrativeEradication = true ∧
    (art351IllegalPlantationModel.expected { base with opiumPoppyPlants := 500 }).custodialBracket =
      some .upToFiveYearsDetentionOrSurveillance ∧
    (art351IllegalPlantationModel.expected { base with opiumPoppyPlants := 2_999 }).custodialBracket =
      some .upToFiveYearsDetentionOrSurveillance ∧
    (art351IllegalPlantationModel.expected { base with opiumPoppyPlants := 3_000 }).custodialBracket =
      some .fiveToFifteenYearsFixed ∧
    (art351IllegalPlantationModel.expected { base with cannabisPlants := 4_999 }).criminalLiability = .negated ∧
    (art351IllegalPlantationModel.expected { base with cannabisPlants := 5_000 }).custodialBracket =
      some .upToFiveYearsDetentionOrSurveillance ∧
    (art351IllegalPlantationModel.expected { base with cannabisPlants := 29_999 }).custodialBracket =
      some .upToFiveYearsDetentionOrSurveillance ∧
    (art351IllegalPlantationModel.expected { base with cannabisPlants := 30_000 }).custodialBracket =
      some .fiveToFifteenYearsFixed ∧
    (art351IllegalPlantationModel.expected { base with ungerminatedPoppySqm := 199 }).criminalLiability = .negated ∧
    (art351IllegalPlantationModel.expected { base with ungerminatedPoppySqm := 200 }).custodialBracket =
      some .upToFiveYearsDetentionOrSurveillance ∧
    (art351IllegalPlantationModel.expected { base with ungerminatedPoppySqm := 1_199 }).custodialBracket =
      some .upToFiveYearsDetentionOrSurveillance ∧
    (art351IllegalPlantationModel.expected { base with ungerminatedPoppySqm := 1_200 }).custodialBracket =
      some .fiveToFifteenYearsFixed ∧
    (art351IllegalPlantationModel.expected { base with ungerminatedCannabisSqm := 1_999 }).criminalLiability = .negated ∧
    (art351IllegalPlantationModel.expected { base with ungerminatedCannabisSqm := 2_000 }).custodialBracket =
      some .upToFiveYearsDetentionOrSurveillance ∧
    (art351IllegalPlantationModel.expected { base with ungerminatedCannabisSqm := 11_999 }).custodialBracket =
      some .upToFiveYearsDetentionOrSurveillance ∧
    (art351IllegalPlantationModel.expected { base with ungerminatedCannabisSqm := 12_000 }).custodialBracket =
      some .fiveToFifteenYearsFixed ∧
    (art351IllegalPlantationModel.expected
      { base with opiumPoppyPlants := 1, replantedAfterPoliceHandling := true }).custodialBracket =
      some .upToFiveYearsDetentionOrSurveillance ∧
    (art351IllegalPlantationModel.expected
      { base with opiumPoppyPlants := 1, eradicationMode := .resistedEradication }).custodialBracket =
      some .upToFiveYearsDetentionOrSurveillance := by
  decide

/-- 定理 17（第351条第3款“在收获前自动铲除的，可以免除处罚”强制时间截断与自愿性双要件充要定理）：
对任意非法种植案件 `f`：
第351条第3款免除处罚资格 `para3PenaltyExemptionEligible = true` 成立，**当且仅当**：
1. 案件已构成第351条第1款或第2款犯罪（`criminalLiability = .established`）；
2. 铲除方式严格为**自动铲除**（`eradicationMode = .voluntarySelfEradication`，强制铲除与抗拒铲除恒排除）；且
3. 时间严格处于**收获前**（`harvestStage = .beforeHarvest`，一旦进入收获时或收获后 `.atOrAfterHarvest`，纵使自动销毁残株亦恒不享有第3款免罚资格！）。 -/
theorem art351_para3_voluntary_pre_harvest_eradication_cutoff_iff
    (f : Art351PlantationFacts) :
    ((art351IllegalPlantationModel.expected f).para3PenaltyExemptionEligible = true ↔
      (art351IllegalPlantationModel.expected f).criminalLiability = .established ∧
      f.eradicationMode = .voluntarySelfEradication ∧
      f.harvestStage = .beforeHarvest) ∧
    (f.harvestStage = .atOrAfterHarvest →
      (art351IllegalPlantationModel.expected f).para3PenaltyExemptionEligible = false) ∧
    (f.eradicationMode ≠ .voluntarySelfEradication →
      (art351IllegalPlantationModel.expected f).para3PenaltyExemptionEligible = false) := by
  refine ⟨?_, ?_, ?_⟩
  · cases hconf : f.illegalPlantingConfirmed <;>
      cases hpos : hasAnyPositivePlantation f <;>
      cases hL : isArt351LargeQuantity f <;>
      cases hR : isArt351RelativelyLargeQuantity f <;>
      cases hrep : f.replantedAfterPoliceHandling <;>
      cases hem : f.eradicationMode <;>
      cases hst : f.harvestStage <;>
      simp [art351IllegalPlantationModel, evalArt351Disposition,
        hconf, hpos, hL, hR, hrep, hem, hst]
  · intro hst
    cases hconf : f.illegalPlantingConfirmed <;>
      cases hpos : hasAnyPositivePlantation f <;>
      cases hL : isArt351LargeQuantity f <;>
      cases hR : isArt351RelativelyLargeQuantity f <;>
      cases hrep : f.replantedAfterPoliceHandling <;>
      cases hem : f.eradicationMode <;>
      simp [art351IllegalPlantationModel, evalArt351Disposition,
        hconf, hpos, hL, hR, hrep, hem, hst]
  · intro hem
    cases hconf : f.illegalPlantingConfirmed <;>
      cases hpos : hasAnyPositivePlantation f <;>
      cases hL : isArt351LargeQuantity f <;>
      cases hR : isArt351RelativelyLargeQuantity f <;>
      cases hrep : f.replantedAfterPoliceHandling <;>
      cases em : f.eradicationMode <;>
      cases hst : f.harvestStage <;>
      simp_all [art351IllegalPlantationModel, evalArt351Disposition]

/-- 《刑法》第352条联读《法释〔2016〕8号》第10条非法买卖、运输、携带、持有未经灭活的毒品原植物种子或幼苗输入。 -/
@[legal_model] structure Art352SeedSeedlingFacts where
  conductConfirmed : FactStatus
  isUninactivated : FactStatus
  poppySeedGrams : Nat
  poppySeedlings : Nat
  cannabisSeedGrams : Nat
  cannabisSeedlings : Nat
  otherRelativelyLargeSeedOrSeedling : Bool
  deriving DecidableEq, Repr

/-- 依《刑法》第352条与《解释》第10条判定是否构成非法买卖、运输、携带、持有毒品原植物种子、幼苗罪（处0–36个月，并处或者单处罚金）。 -/
@[legal_model] def evalArt352SeedCrime (f : Art352SeedSeedlingFacts) :
    FactStatus × Option NarcoticsCustodialBracket × Option NarcoticsPropertyPenalty :=
  let qtyHit :=
    decide (50 ≤ f.poppySeedGrams) ||
    decide (5_000 ≤ f.poppySeedlings) ||
    decide (50_000 ≤ f.cannabisSeedGrams) ||
    decide (50_000 ≤ f.cannabisSeedlings) ||
    f.otherRelativelyLargeSeedOrSeedling
  let liab := f.conductConfirmed.and (f.isUninactivated.and (FactStatus.ofBool qtyHit))
  if liab == .established then
    (liab, some .upToThreeYearsDetentionOrSurveillance, some .concurrentOrStandaloneFine)
  else
    (liab, none, none)

/-- 《刑法》第352条联读《法释〔2016〕8号》第10条的未经灭活毒品原植物种子、幼苗入罪门槛与并处或单处罚金模型。 -/
@[legal_model] def art352SeedSeedlingModel : LegalModel (Art352SeedSeedlingFacts → FactStatus × Option NarcoticsCustodialBracket × Option NarcoticsPropertyPenalty) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 352, "1"⟩, "非法买卖、运输、携带、持有未经灭活的罂粟等毒品原植物种子或者幼苗，数量较大的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩, "本法所称以上、以下、以内，包括本数。"⟩, .relatedProvision, "第99条以上、以下、以内包括本数。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 10, "1"⟩, "非法买卖、运输、携带、持有未经灭活的毒品原植物种子或者幼苗，具有下列情形之一的，应当认定为刑法第三百五十二条规定的“数量较大”：\n（一）罂粟种子五十克以上、罂粟幼苗五千株以上的；\n（二）大麻种子五十千克以上、大麻幼苗五万株以上的；\n（三）其他毒品原植物种子或者幼苗数量较大的。"⟩, .relatedProvision, "《法释〔2016〕8号》第10条罂粟种子50克、罂粟幼苗5,000株、大麻种子50千克、大麻幼苗50,000株数量较大标准。"⟩ ]
     conclusion := "第352条须同时满足“未经灭活”活性要件与《解释》第10条四项数量较大阈值之一，法定附加刑为第六章第七节唯一的“并处或者单处罚金”。"
     scopeNote := "已经灭活丧失发芽繁殖能力的罂粟籽等不构成第352条犯罪。" },
   evalArt352SeedCrime⟩

private theorem art352SeedSeedlingModel_anchor :
    art352SeedSeedlingModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 352, "1"⟩ ∧
    art352SeedSeedlingModel.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 10, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 18（第352条 × 《解释》第10条“未经灭活”活性门禁、种苗四维阈值边界与“并处或者单处罚金”唯一性定理）：
1. 已灭活种苗（`isUninactivated = .negated`）不论克重或株数多大恒不构罪；
2. 行为与未经灭活均确证时，入罪当且仅当罂粟种子 `≥ 50` 克（`49 / 50` 边界）、罂粟幼苗 `≥ 5,000` 株（`4,999 / 5,000` 边界）、大麻种子 `≥ 50,000` 克（`49,999 / 50,000` 边界）、大麻幼苗 `≥ 50,000` 株或其他数量较大成立，且附加刑模式为 `.concurrentOrStandaloneFine`。 -/
theorem art352_uninactivated_seeds_and_seedlings_iff
    (f : Art352SeedSeedlingFacts) :
    (f.isUninactivated = .negated →
      (art352SeedSeedlingModel.expected f).1 = .negated ∧
      (art352SeedSeedlingModel.expected f).2.1 = none) ∧
    ((art352SeedSeedlingModel.expected f).1 = .established ↔
      f.conductConfirmed = .established ∧
      f.isUninactivated = .established ∧
      (50 ≤ f.poppySeedGrams ∨
       5_000 ≤ f.poppySeedlings ∨
       50_000 ≤ f.cannabisSeedGrams ∨
       50_000 ≤ f.cannabisSeedlings ∨
       f.otherRelativelyLargeSeedOrSeedling = true)) ∧
    (art352SeedSeedlingModel.expected
      ⟨.established, .established, 49, 4_999, 49_999, 49_999, false⟩).1 = .negated ∧
    (art352SeedSeedlingModel.expected
      ⟨.established, .established, 50, 0, 0, 0, false⟩) =
      (.established, some .upToThreeYearsDetentionOrSurveillance, some .concurrentOrStandaloneFine) ∧
    (art352SeedSeedlingModel.expected
      ⟨.established, .established, 0, 5_000, 0, 0, false⟩).1 = .established := by
  refine ⟨?_, ?_, by decide, by decide, by decide⟩
  · intro hneg
    cases hc : f.conductConfirmed <;>
      simp [art352SeedSeedlingModel, evalArt352SeedCrime, FactStatus.and, hc, hneg]
  · cases hc : f.conductConfirmed <;>
      cases hu : f.isUninactivated <;>
      by_cases h1 : 50 ≤ f.poppySeedGrams <;>
      by_cases h2 : 5_000 ≤ f.poppySeedlings <;>
      by_cases h3 : 50_000 ≤ f.cannabisSeedGrams <;>
      by_cases h4 : 50_000 ≤ f.cannabisSeedlings <;>
      cases h5 : f.otherRelativelyLargeSeedOrSeedling <;>
      simp [art352SeedSeedlingModel, evalArt352SeedCrime,
        FactStatus.and, FactStatus.ofBool, hc, hu, h1, h2, h3, h4, h5]

/-! ## 4. 第353条引诱强迫吸毒、第354条容留吸毒并罚、第355条麻精药品双轨路由与第356条毒品再犯对第65条一般累犯四象限非对称体系 -/

/-- 《刑法》第353条第1—2款促成他人吸食、注射毒品的四类行为方式（前三类属第1款，强迫属第2款重罪）。 -/
@[legal_model, legal_non_action] inductive Art353ConductMode where
  | inducing
  | instigating
  | deceiving
  | forcing
  deriving DecidableEq, Repr

@[legal_model] def art353ConductModes : LegalModel (List Art353ConductMode) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 353, "1"⟩, "引诱、教唆、欺骗他人吸食、注射毒品的，处三年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 353, "2"⟩, "强迫他人吸食、注射毒品的，处三年以上十年以下有期徒刑，并处罚金。"⟩, .relatedProvision, "第353条第2款强迫他人吸食、注射毒品处三年以上十年以下有期徒刑并处罚金。"⟩ ]
     conclusion := "引诱、教唆、欺骗适用第353条第1款两档（0–36 / 36–84个月），强迫他人吸食、注射毒品直接适用第2款重刑档（36–120个月）。"
     scopeNote := "针对未成年人实施上述四类行为中任一行为的，均依第353条第3款法定从重处罚。" },
   [ .inducing, .instigating, .deceiving, .forcing ]⟩

@[legal_model] def art353ConductModesMapping :
    LegalModel.EnumerationMapping art353ConductModes where
  entries := [
      ("引诱", [.inducing]),
      ("教唆", [.instigating]),
      ("欺骗", [.deceiving]),
      ("强迫他人吸食、注射毒品", [.forcing]) ]

private theorem art353ConductModes_anchor :
    art353ConductModes.provision = ⟨.registered "cn_08_001", "2024-03-01", 353, "1"⟩ ∧
    art353ConductModes.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 353, "2"⟩ ] ∧
    art353ConductModes.expected = [ .inducing, .instigating, .deceiving, .forcing ] := ⟨rfl, rfl, rfl⟩

/-- 《法释〔2016〕8号》第11条认定《刑法》第353条第1款引诱、教唆、欺骗他人吸毒“情节严重”（升入36–84个月）的五项法定情形。 -/
@[legal_model, legal_non_action] inductive Art353InducingSeriousTrigger where
  | multipleVictimsOrTimes
  | seriousHealthHarm
  | causedViolentOrTrafficCrime
  | stateFunctionaryInducer
  | otherSeriousInducingPlot
  deriving DecidableEq, Repr

@[legal_model] def art353InducingSeriousTriggers : LegalModel (List Art353InducingSeriousTrigger) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 11, "1"⟩, "引诱、教唆、欺骗他人吸食、注射毒品，具有下列情形之一的，应当认定为刑法第三百五十三条第一款规定的“情节严重”：\n（一）引诱、教唆、欺骗多人或者多次引诱、教唆、欺骗他人吸食、注射毒品的；\n（二）对他人身体健康造成严重危害的；\n（三）导致他人实施故意杀人、故意伤害、交通肇事等犯罪行为的；\n（四）国家工作人员引诱、教唆、欺骗他人吸食、注射毒品的；\n（五）其他情节严重的情形。"⟩
     methods := [.literal, .systematic]
     supporting := []
     conclusion := "引诱、教唆、欺骗多人或多次实施、严重危害他人身体健康、导致他人实施故意杀人/故意伤害/交通肇事等犯罪、国家工作人员实施或其他情节严重情形之一的，升入36–84个月量刑档。"
     scopeNote := "第353条第2款强迫吸毒无须借助“情节严重”即直接适用36–120个月量刑档。" },
   [ .multipleVictimsOrTimes, .seriousHealthHarm, .causedViolentOrTrafficCrime, .stateFunctionaryInducer, .otherSeriousInducingPlot ]⟩

@[legal_model] def art353InducingSeriousTriggersMapping :
    LegalModel.EnumerationMapping art353InducingSeriousTriggers where
  entries := [
      ("引诱、教唆、欺骗多人", [.multipleVictimsOrTimes]),
      ("对他人身体健康造成严重危害", [.seriousHealthHarm]),
      ("故意杀人、故意伤害、交通肇事", [.causedViolentOrTrafficCrime]),
      ("国家工作人员引诱", [.stateFunctionaryInducer]),
      ("其他情节严重的情形", [.otherSeriousInducingPlot]) ]

private theorem art353InducingSeriousTriggers_anchor :
    art353InducingSeriousTriggers.provision = ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 11, "1"⟩ ∧
    art353InducingSeriousTriggers.supporting.map (·.provision) = [] ∧
    art353InducingSeriousTriggers.expected = [ .multipleVictimsOrTimes, .seriousHealthHarm, .causedViolentOrTrafficCrime, .stateFunctionaryInducer, .otherSeriousInducingPlot ] := ⟨rfl, rfl, rfl⟩

/-- 《刑法》第353条第1—3款联读《法释〔2016〕8号》第11条案件事实输入。 -/
@[legal_model] structure Art353DrugUseFacts where
  conductConfirmed : FactStatus
  mode : Art353ConductMode
  seriousTrigger : Option Art353InducingSeriousTrigger
  victimIsMinor : Bool
  deriving DecidableEq, Repr

/-- 《刑法》第353条处断输出：刑事责任、主刑幅度、财产刑模式及第3款涉未成年人法定从重标记。 -/
@[legal_model] structure Art353Disposition where
  criminalLiability : FactStatus
  custodialBracket : Option NarcoticsCustodialBracket
  propertyPenalty : Option NarcoticsPropertyPenalty
  minorVictimHeavyPunishment : Bool
  deriving DecidableEq, Repr

/-- 依《刑法》第353条第1—3款与《解释》第11条核定引诱、教唆、欺骗与强迫他人吸毒处断。 -/
@[legal_model] def evalArt353Disposition (f : Art353DrugUseFacts) : Art353Disposition :=
  if f.conductConfirmed != .established then
    ⟨f.conductConfirmed, none, none, false⟩
  else
    match f.mode with
    | .forcing =>
      ⟨.established, some .threeToTenYearsFixed, some .mandatoryFine, f.victimIsMinor⟩
    | .inducing | .instigating | .deceiving =>
      if f.seriousTrigger.isSome then
        ⟨.established, some .threeToSevenYearsFixed, some .mandatoryFine, f.victimIsMinor⟩
      else
        ⟨.established, some .upToThreeYearsDetentionOrSurveillance, some .mandatoryFine, f.victimIsMinor⟩

/-- 《刑法》第353条第1—3款联读《法释〔2016〕8号》第11条的引诱教唆欺骗与强迫吸毒量刑阶梯及未成年人被害人从重模型。 -/
@[legal_model] def art353InducingForcingModel : LegalModel (Art353DrugUseFacts → Art353Disposition) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 353, "1"⟩, "引诱、教唆、欺骗他人吸食、注射毒品的，处三年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 353, "2"⟩, "强迫他人吸食、注射毒品的，处三年以上十年以下有期徒刑，并处罚金。"⟩, .relatedProvision, "第353条第2款强迫他人吸食、注射毒品处三年以上十年以下有期徒刑并处罚金。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 353, "3"⟩, "引诱、教唆、欺骗或者强迫未成年人吸食、注射毒品的，从重处罚。"⟩, .relatedProvision, "第353条第3款引诱、教唆、欺骗或者强迫未成年人吸食、注射毒品的从重处罚。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩, "本法所称以上、以下、以内，包括本数。"⟩, .relatedProvision, "第99条以上、以下、以内包括本数。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 11, "1"⟩, "引诱、教唆、欺骗他人吸食、注射毒品，具有下列情形之一的，应当认定为刑法第三百五十三条第一款规定的“情节严重”：\n（一）引诱、教唆、欺骗多人或者多次引诱、教唆、欺骗他人吸食、注射毒品的；\n（二）对他人身体健康造成严重危害的；\n（三）导致他人实施故意杀人、故意伤害、交通肇事等犯罪行为的；\n（四）国家工作人员引诱、教唆、欺骗他人吸食、注射毒品的；\n（五）其他情节严重的情形。"⟩, .relatedProvision, "《法释〔2016〕8号》第11条引诱、教唆、欺骗他人吸毒情节严重五项标准。"⟩ ]
     conclusion := "引诱、教唆、欺骗按是否命中《解释》第11条分处0–36与36–84个月；强迫吸毒直接处36–120个月；未成年人被害人在全部四类行为下均触发第3款法定从重。"
     scopeNote := "各档均依法并处罚金。" },
   evalArt353Disposition⟩

private theorem art353InducingForcingModel_anchor :
    art353InducingForcingModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 353, "1"⟩ ∧
    art353InducingForcingModel.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 353, "2"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 353, "3"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 11, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 19（第353条引诱教唆欺骗两档分流、强迫吸毒无门槛重刑支配及第3款未成年被害人全模态从重充要定理）：
在行为确证下：
1. 强迫吸毒（`.forcing`）无论有否《解释》第11条情节，恒处 `36–120` 个月并处罚金，其下限（`36 > 0`）严格高于第1款基础档且上限（`120 > 84`）严格高于第1款情节严重档；
2. 引诱、教唆、欺骗三类行为在 `seriousTrigger = none` 时处 `0–36` 个月，在 `seriousTrigger.isSome` 时升入 `36–84` 个月；
3. 对全部四类行为模式 `m : Art353ConductMode`，第3款法定从重 `minorVictimHeavyPunishment = true` 当且仅当 `victimIsMinor = true`。 -/
theorem art353_inducing_vs_forcing_and_minor_aggravation_iff
    (trig : Option Art353InducingSeriousTrigger)
    (m : Art353ConductMode) (minor : Bool) :
    (art353InducingForcingModel.expected ⟨.established, .forcing, trig, minor⟩).custodialBracket =
      some .threeToTenYearsFixed ∧
    (custodialBracketSpec .upToThreeYearsDetentionOrSurveillance).minMonths <
      (custodialBracketSpec .threeToTenYearsFixed).minMonths ∧
    (custodialBracketSpec .threeToSevenYearsFixed).maxFixedMonths <
      (custodialBracketSpec .threeToTenYearsFixed).maxFixedMonths ∧
    (m ≠ .forcing →
      ((art353InducingForcingModel.expected ⟨.established, m, trig, minor⟩).custodialBracket =
        some .threeToSevenYearsFixed ↔ trig.isSome = true)) ∧
    (m ≠ .forcing →
      ((art353InducingForcingModel.expected ⟨.established, m, trig, minor⟩).custodialBracket =
        some .upToThreeYearsDetentionOrSurveillance ↔ trig = none)) ∧
    ((art353InducingForcingModel.expected ⟨.established, m, trig, minor⟩).minorVictimHeavyPunishment =
      true ↔ minor = true) := by
  refine ⟨rfl, by decide, by decide, ?_, ?_, ?_⟩
  · intro hm; cases m <;> cases trig <;> simp_all [art353InducingForcingModel, evalArt353Disposition]
  · intro hm; cases m <;> cases trig <;> simp_all [art353InducingForcingModel, evalArt353Disposition]
  · cases m <;> cases trig <;> cases minor <;> simp [art353InducingForcingModel, evalArt353Disposition]

/-- 《法释〔2016〕8号》第12条第2—3款容留吸毒与贩卖毒品并罚分流及第14条第2款涉毒信息网络竞合的五类罪数处断方式。 -/
@[legal_model, legal_non_action] inductive NarcoticsConcurrenceMode where
  | nonCriminalCloseRelative
  | providingVenueArt354Only
  | traffickingArt347Only
  | cumulativeTraffickingAndVenue
  | singleHeavierCyberConcurrence
  deriving DecidableEq, Repr

@[legal_model] def narcoticsConcurrenceModes : LegalModel (List NarcoticsConcurrenceMode) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 12, "2"⟩, "向他人贩卖毒品后又容留其吸食、注射毒品，或者容留他人吸食、注射毒品并向其贩卖毒品，符合前款规定的容留他人吸毒罪的定罪条件的，以贩卖毒品罪和容留他人吸毒罪数罪并罚。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 12, "3"⟩, "容留近亲属吸食、注射毒品，情节显著轻微危害不大的，不作为犯罪处理；需要追究刑事责任的，可以酌情从宽处罚。"⟩, .relatedProvision, "第12条第3款容留近亲属吸毒情节显著轻微危害不大的不作为犯罪处理。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 14, "2"⟩, "实施刑法第二百八十七条之一、第二百八十七条之二规定的行为，同时构成贩卖毒品罪、非法买卖制毒物品罪、传授犯罪方法罪等犯罪的，依照处罚较重的规定定罪处罚。"⟩, .relatedProvision, "第14条第2款非法利用信息网络同时构成贩卖毒品罪等犯罪的依照处罚较重的规定定罪处罚。"⟩ ]
     conclusion := "《法释〔2016〕8号》在罪数处断上严格区分近亲属轻微容留不作为犯罪处理、单独容留吸毒罪、单独贩卖毒品罪、贩毒又容留吸毒的强制数罪并罚，以及涉毒信息网络同时构成贩毒等罪的择一重罪处断。"
     scopeNote := "数罪并罚依《刑法》第69条合并决定执行刑期，择一重罪依所触犯较重规定单独定罪量刑。" },
   [ .nonCriminalCloseRelative, .providingVenueArt354Only, .traffickingArt347Only, .cumulativeTraffickingAndVenue, .singleHeavierCyberConcurrence ]⟩

@[legal_model] def narcoticsConcurrenceModesMapping :
    LegalModel.EnumerationMapping narcoticsConcurrenceModes where
  entries := [
      ("不作为犯罪处理", [.nonCriminalCloseRelative]),
      ("容留他人吸毒罪", [.providingVenueArt354Only]),
      ("贩卖毒品罪", [.traffickingArt347Only]),
      ("数罪并罚", [.cumulativeTraffickingAndVenue]),
      ("依照处罚较重的规定定罪处罚", [.singleHeavierCyberConcurrence]) ]

private theorem narcoticsConcurrenceModes_anchor :
    narcoticsConcurrenceModes.provision = ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 12, "2"⟩ ∧
    narcoticsConcurrenceModes.supporting.map (·.provision) = [
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 12, "3"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 14, "2"⟩ ] ∧
    narcoticsConcurrenceModes.expected = [ .nonCriminalCloseRelative, .providingVenueArt354Only, .traffickingArt347Only, .cumulativeTraffickingAndVenue, .singleHeavierCyberConcurrence ] := ⟨rfl, rfl, rfl⟩

/-- 《刑法》第354条联读《法释〔2016〕8号》第12条第1—3款容留他人吸毒及贩毒并罚案件事实输入。 -/
@[legal_model] structure Art354VenueFacts where
  providingVenueConfirmed : FactStatus
  singleEpisodePersons : Nat
  timesWithinTwoYears : Nat
  monthsSincePriorVenueAdminPenalty : Option Nat
  accommodatedMinor : Bool
  forProfitMotive : Bool
  causedSeriousConsequences : Bool
  otherCriminalVenuePlot : Bool
  allUsersAreCloseRelatives : Bool
  manifestlyMinorLittleHarm : Bool
  alsoTraffickedDrugsConfirmed : Bool
  deriving DecidableEq, Repr

/-- 《刑法》第354条处断输出：容留吸毒罪单独构罪标记、罪数处断模式、容留罪主刑幅度及近亲属酌定从宽资格。 -/
@[legal_model] structure Art354Disposition where
  venueCrimeConstituted : Bool
  concurrenceMode : NarcoticsConcurrenceMode
  venueCustodialBracket : Option NarcoticsCustodialBracket
  closeRelativeDiscretionaryLeniency : Bool
  deriving DecidableEq, Repr

/-- 判定是否满足《法释〔2016〕8号》第12条第1款第1—7项容留他人吸毒罪入罪标准（“多人”与“多次”法定标准均为 `≥ 3`，“二年内”为 `≤ 24` 个月）。 -/
@[legal_model] def meetsJiArt12Para1VenueThreshold (f : Art354VenueFacts) : Bool :=
  let priorAdminWithin2Yrs :=
    match f.monthsSincePriorVenueAdminPenalty with
    | some m => decide (m ≤ 24)
    | none => false
  decide (3 ≤ f.singleEpisodePersons) ||
  decide (3 ≤ f.timesWithinTwoYears) ||
  priorAdminWithin2Yrs ||
  f.accommodatedMinor ||
  f.forProfitMotive ||
  f.causedSeriousConsequences ||
  f.otherCriminalVenuePlot

/-- 依《刑法》第354条与《解释》第12条第1—3款核定容留他人吸毒罪及与贩卖毒品罪的并罚分流。 -/
@[legal_model] def evalArt354Disposition (f : Art354VenueFacts) : Art354Disposition :=
  let closeRelSafeHarbor := f.allUsersAreCloseRelatives && f.manifestlyMinorLittleHarm
  let venueValid :=
    f.providingVenueConfirmed == .established &&
    meetsJiArt12Para1VenueThreshold f &&
    !closeRelSafeHarbor
  if venueValid then
    let mode : NarcoticsConcurrenceMode :=
      if f.alsoTraffickedDrugsConfirmed then
        .cumulativeTraffickingAndVenue
      else
        .providingVenueArt354Only
    ⟨true, mode, some .upToThreeYearsDetentionOrSurveillance, f.allUsersAreCloseRelatives⟩
  else if f.alsoTraffickedDrugsConfirmed then
    ⟨false, .traffickingArt347Only, none, false⟩
  else
    ⟨false, .nonCriminalCloseRelative, none, false⟩

/-- 《刑法》第354条联读《法释〔2016〕8号》第12条第1—3款的容留他人吸毒入罪门槛、近亲属安全港与贩毒容留数罪并罚模型。 -/
@[legal_model] def art354ProvidingVenueModel : LegalModel (Art354VenueFacts → Art354Disposition) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 354, "1"⟩, "容留他人吸食、注射毒品的，处三年以下有期徒刑、拘役或者管制，并处罚金。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "1"⟩, "走私、贩卖、运输、制造毒品，无论数量多少，都应当追究刑事责任，予以刑事处罚。"⟩, .relatedProvision, "第347条第1款贩卖毒品罪定罪基础。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩, "本法所称以上、以下、以内，包括本数。"⟩, .relatedProvision, "第99条以上、以下、以内包括本数。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 12, "1"⟩, "容留他人吸食、注射毒品，具有下列情形之一的，应当依照刑法第三百五十四条的规定，以容留他人吸毒罪定罪处罚：\n（一）一次容留多人吸食、注射毒品的；\n（二）二年内多次容留他人吸食、注射毒品的；\n（三）二年内曾因容留他人吸食、注射毒品受过行政处罚的；\n（四）容留未成年人吸食、注射毒品的；\n（五）以牟利为目的容留他人吸食、注射毒品的；\n（六）容留他人吸食、注射毒品造成严重后果的；\n（七）其他应当追究刑事责任的情形。"⟩, .relatedProvision, "《法释〔2016〕8号》第12条第1款容留他人吸毒七项定罪标准。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 12, "2"⟩, "向他人贩卖毒品后又容留其吸食、注射毒品，或者容留他人吸食、注射毒品并向其贩卖毒品，符合前款规定的容留他人吸毒罪的定罪条件的，以贩卖毒品罪和容留他人吸毒罪数罪并罚。"⟩, .relatedProvision, "《法释〔2016〕8号》第12条第2款贩卖毒品并容留吸毒符合容留定罪条件的数罪并罚。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 12, "3"⟩, "容留近亲属吸食、注射毒品，情节显著轻微危害不大的，不作为犯罪处理；需要追究刑事责任的，可以酌情从宽处罚。"⟩, .relatedProvision, "《法释〔2016〕8号》第12条第3款容留近亲属情节显著轻微不作为犯罪处理或酌情从宽。"⟩ ]
     conclusion := "容留吸毒须满足一次≥3人、二年内≥3次、二年内（≤24个月）受过行政处罚、容留未成年人、牟利等七项之一且非近亲属显著轻微；同时构成贩毒与容留吸毒的强制数罪并罚。"
     scopeNote := "向他人贩卖毒品后容留其吸毒但未达容留他人吸毒罪定罪条件的，仅以贩卖毒品罪一罪定罪处罚。" },
   evalArt354Disposition⟩

private theorem art354ProvidingVenueModel_anchor :
    art354ProvidingVenueModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 354, "1"⟩ ∧
    art354ProvidingVenueModel.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 347, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 12, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 12, "2"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 12, "3"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 20（第354条 × 《解释》第12条容留吸毒“3人/3次/24个月”边界、近亲属出罪安全港与贩毒容留强制数罪并罚定理）：
1. 一次容留 `2` 人且二年内 `2` 次、距前次行政处罚 `25` 个月且无未成年人/牟利等情节时，不构成容留他人吸毒罪；若同时贩毒则仅定贩卖毒品罪一罪（`.traffickingArt347Only`）；
2. 一次容留 `3` 人、二年内 `3` 次、距前次行政处罚 `24` 个月或容留未成年人时（非近亲属显著轻微），构成容留他人吸毒罪（`0–36` 个月），且若同时贩卖毒品则强制实行**数罪并罚**（`.cumulativeTraffickingAndVenue`）；
3. 容留近亲属且情节显著轻微危害不大的，即使达到人数或次数门槛仍依法排除容留罪（`venueCrimeConstituted = false`）。 -/
theorem art354_providing_venue_and_trafficking_concurrence_iff
    (f : Art354VenueFacts) :
    ((art354ProvidingVenueModel.expected f).venueCrimeConstituted = true ↔
      f.providingVenueConfirmed = .established ∧
      meetsJiArt12Para1VenueThreshold f = true ∧
      ¬ (f.allUsersAreCloseRelatives = true ∧ f.manifestlyMinorLittleHarm = true)) ∧
    ((art354ProvidingVenueModel.expected f).concurrenceMode = .cumulativeTraffickingAndVenue ↔
      (art354ProvidingVenueModel.expected f).venueCrimeConstituted = true ∧
      f.alsoTraffickedDrugsConfirmed = true) ∧
    (art354ProvidingVenueModel.expected
      { providingVenueConfirmed := .established, singleEpisodePersons := 2, timesWithinTwoYears := 2,
        monthsSincePriorVenueAdminPenalty := some 25, accommodatedMinor := false,
        forProfitMotive := false, causedSeriousConsequences := false, otherCriminalVenuePlot := false,
        allUsersAreCloseRelatives := false, manifestlyMinorLittleHarm := false,
        alsoTraffickedDrugsConfirmed := true }).concurrenceMode = .traffickingArt347Only ∧
    (art354ProvidingVenueModel.expected
      { providingVenueConfirmed := .established, singleEpisodePersons := 3, timesWithinTwoYears := 1,
        monthsSincePriorVenueAdminPenalty := none, accommodatedMinor := false,
        forProfitMotive := false, causedSeriousConsequences := false, otherCriminalVenuePlot := false,
        allUsersAreCloseRelatives := false, manifestlyMinorLittleHarm := false,
        alsoTraffickedDrugsConfirmed := true }).concurrenceMode = .cumulativeTraffickingAndVenue ∧
    (art354ProvidingVenueModel.expected
      { providingVenueConfirmed := .established, singleEpisodePersons := 1, timesWithinTwoYears := 1,
        monthsSincePriorVenueAdminPenalty := some 24, accommodatedMinor := false,
        forProfitMotive := false, causedSeriousConsequences := false, otherCriminalVenuePlot := false,
        allUsersAreCloseRelatives := false, manifestlyMinorLittleHarm := false,
        alsoTraffickedDrugsConfirmed := false }).concurrenceMode = .providingVenueArt354Only ∧
    (art354ProvidingVenueModel.expected
      { providingVenueConfirmed := .established, singleEpisodePersons := 3, timesWithinTwoYears := 3,
        monthsSincePriorVenueAdminPenalty := none, accommodatedMinor := false,
        forProfitMotive := false, causedSeriousConsequences := false, otherCriminalVenuePlot := false,
        allUsersAreCloseRelatives := true, manifestlyMinorLittleHarm := true,
        alsoTraffickedDrugsConfirmed := false }).venueCrimeConstituted = false := by
  refine ⟨?_, ?_, by decide, by decide, by decide, by decide⟩
  · cases hc : f.providingVenueConfirmed <;>
      cases hm : meetsJiArt12Para1VenueThreshold f <;>
      cases hr : f.allUsersAreCloseRelatives <;>
      cases hl : f.manifestlyMinorLittleHarm <;>
      cases ht : f.alsoTraffickedDrugsConfirmed <;>
      simp [art354ProvidingVenueModel, evalArt354Disposition, hc, hm, hr, hl, ht]
  · cases hc : f.providingVenueConfirmed <;>
      cases hm : meetsJiArt12Para1VenueThreshold f <;>
      cases hr : f.allUsersAreCloseRelatives <;>
      cases hl : f.manifestlyMinorLittleHarm <;>
      cases ht : f.alsoTraffickedDrugsConfirmed <;>
      simp [art354ProvidingVenueModel, evalArt354Disposition, hc, hm, hr, hl, ht]

/-- 《刑法》第355条第1款与《法释〔2016〕8号》第13条第1—2款管制麻精药品从业人员非法提供案件的四类分流结果。 -/
@[legal_model, legal_non_action] inductive Art355SupplyRoute where
  | basicSupply0To36MonthsNoSurveillance
  | seriousSupply36To84Months
  | routedToArt347Trafficking
  deriving DecidableEq, Repr

@[legal_model] def art355SupplyRoutes : LegalModel (List Art355SupplyRoute) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 355, "1"⟩, "依法从事生产、运输、管理、使用国家管制的麻醉药品、精神药品的人员，违反国家规定，向吸食、注射毒品的人提供国家规定管制的能够使人形成瘾癖的麻醉药品、精神药品的，处三年以下有期徒刑或者拘役，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。向走私、贩卖毒品的犯罪分子或者以牟利为目的，向吸食、注射毒品的人提供国家规定管制的能够使人形成瘾癖的麻醉药品、精神药品的，依照本法第三百四十七条的规定定罪处罚。"⟩
     methods := [.literal, .systematic]
     supporting := []
     conclusion := "管制麻精药品从业人员向吸毒人无牟利非法提供的，按是否达情节严重分处0–36个月（或拘役，无管制）与36–84个月；若向走私贩卖毒品罪犯提供或以牟利为目的提供，一律转依第347条定罪处罚。"
     scopeNote := "非依法从事生产、运输、管理、使用管制麻精药品的人员不适用第355条轻刑优待。" },
   [ .basicSupply0To36MonthsNoSurveillance, .seriousSupply36To84Months, .routedToArt347Trafficking ]⟩

@[legal_model] def art355SupplyRoutesMapping :
    LegalModel.EnumerationMapping art355SupplyRoutes where
  entries := [
      ("三年以下有期徒刑或者拘役", [.basicSupply0To36MonthsNoSurveillance]),
      ("三年以上七年以下有期徒刑", [.seriousSupply36To84Months]),
      ("依照本法第三百四十七条", [.routedToArt347Trafficking]) ]

private theorem art355SupplyRoutes_anchor :
    art355SupplyRoutes.provision = ⟨.registered "cn_08_001", "2024-03-01", 355, "1"⟩ ∧
    art355SupplyRoutes.supporting.map (·.provision) = [] ∧
    art355SupplyRoutes.expected = [ .basicSupply0To36MonthsNoSurveillance, .seriousSupply36To84Months, .routedToArt347Trafficking ] := ⟨rfl, rfl, rfl⟩

/-- 《刑法》第355条第1—2款联读《法释〔2016〕8号》第13条第1—2款案件事实输入。 -/
@[legal_model] structure Art355ControlledSupplyFacts where
  illegalSupplyConfirmed : FactStatus
  isAuthorizedControlledPharmaPractitioner : Bool
  suppliedToDrugSmugglerOrTrafficker : Bool
  forProfitMotive : Bool
  activeIngredientUnits : Nat
  adminPenaltyWithinTwoYears : Bool
  multipleRecipientsOrTimes : Bool
  suppliedToMinorDrugUser : Bool
  causedSeriousConsequences : Bool
  otherArt13EntryPlot : Bool
  otherArt13SeriousPlot : Bool
  isUnitOffender : Bool
  deriving DecidableEq, Repr

/-- 依《刑法》第355条第1—2款与《解释》第13条核定非法提供麻醉药品、精神药品罪与第347条路由。 -/
@[legal_model] def evalArt355Supply (f : Art355ControlledSupplyFacts) :
    Option Art355SupplyRoute × Option NarcoticsCustodialBracket × Bool :=
  if f.illegalSupplyConfirmed != .established then
    (none, none, false)
  else if !f.isAuthorizedControlledPharmaPractitioner ||
      f.suppliedToDrugSmugglerOrTrafficker || f.forProfitMotive then
    if 1 ≤ f.activeIngredientUnits then
      (some .routedToArt347Trafficking, none, f.isUnitOffender)
    else
      (none, none, false)
  else
    let item3To5 := f.multipleRecipientsOrTimes || f.suppliedToMinorDrugUser || f.causedSeriousConsequences
    let reachesHalf := halfRelativelyLarge50PctUnits ≤ f.activeIngredientUnits
    let reachesFull := relativelyLargeThresholdUnits ≤ f.activeIngredientUnits
    if reachesFull || (reachesHalf && item3To5) || f.otherArt13SeriousPlot then
      (some .seriousSupply36To84Months, some .threeToSevenYearsFixed, f.isUnitOffender)
    else if reachesHalf || f.adminPenaltyWithinTwoYears || item3To5 || f.otherArt13EntryPlot then
      (some .basicSupply0To36MonthsNoSurveillance, some .upToThreeYearsOrDetention, f.isUnitOffender)
    else
      (none, none, false)

/-- 《刑法》第355条第1—2款联读《法释〔2016〕8号》第13条第1—2款的麻精药品从业人员非法提供与牟利转第347条双轨模型。 -/
@[legal_model] def art355ControlledSupplyModel : LegalModel (Art355ControlledSupplyFacts → Option Art355SupplyRoute × Option NarcoticsCustodialBracket × Bool) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 355, "1"⟩, "依法从事生产、运输、管理、使用国家管制的麻醉药品、精神药品的人员，违反国家规定，向吸食、注射毒品的人提供国家规定管制的能够使人形成瘾癖的麻醉药品、精神药品的，处三年以下有期徒刑或者拘役，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。向走私、贩卖毒品的犯罪分子或者以牟利为目的，向吸食、注射毒品的人提供国家规定管制的能够使人形成瘾癖的麻醉药品、精神药品的，依照本法第三百四十七条的规定定罪处罚。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 355, "2"⟩, "单位犯前款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照前款的规定处罚。"⟩, .relatedProvision, "第355条第2款单位犯前款罪双罚规定。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "1"⟩, "走私、贩卖、运输、制造毒品，无论数量多少，都应当追究刑事责任，予以刑事处罚。"⟩, .relatedProvision, "第347条走私、贩卖、运输、制造毒品罪转致定罪依据。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 13, "1"⟩, "依法从事生产、运输、管理、使用国家管制的麻醉药品、精神药品的人员，违反国家规定，向吸食、注射毒品的人提供国家规定管制的能够使人形成瘾癖的麻醉药品、精神药品，具有下列情形之一的，应当依照刑法第三百五十五条第一款的规定，以非法提供麻醉药品、精神药品罪定罪处罚：\n（一）非法提供麻醉药品、精神药品达到刑法第三百四十七条第三款或者本解释第二条规定的“数量较大”标准最低值的百分之五十，不满“数量较大”标准的；\n（二）二年内曾因非法提供麻醉药品、精神药品受过行政处罚的；\n（三）向多人或者多次非法提供麻醉药品、精神药品的；\n（四）向吸食、注射毒品的未成年人非法提供麻醉药品、精神药品的；\n（五）非法提供麻醉药品、精神药品造成严重后果的；\n（六）其他应当追究刑事责任的情形。"⟩, .relatedProvision, "《法释〔2016〕8号》第13条第1款达到数量较大最低值50%等六项入罪标准。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 13, "2"⟩, "具有下列情形之一的，应当认定为刑法第三百五十五条第一款规定的“情节严重”：\n（一）非法提供麻醉药品、精神药品达到刑法第三百四十七条第三款或者本解释第二条规定的“数量较大”标准的；\n（二）非法提供麻醉药品、精神药品达到前款第一项规定的数量标准，且具有前款第三项至第五项规定的情形之一的；\n（三）其他情节严重的情形。"⟩, .relatedProvision, "《法释〔2016〕8号》第13条第2款达到数量较大标准或50%叠加第3至5项认定情节严重。"⟩ ]
     conclusion := "适格麻精药品从业人员非牟利向吸毒者提供的，按数量较大50%（300,000,000单位）与100%（600,000,000单位）分流两档（基础档不含管制）；一旦具牟利目的或向走私贩毒分子提供即转入第347条（1单位即构罪）。"
     scopeNote := "单位犯第355条罪对单位判处罚金并追究直接责任人员刑事责任。" },
   evalArt355Supply⟩

private theorem art355ControlledSupplyModel_anchor :
    art355ControlledSupplyModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 355, "1"⟩ ∧
    art355ControlledSupplyModel.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 355, "2"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 13, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 13, "2"⟩ ] := ⟨rfl, rfl⟩

/-- 《法释〔2016〕8号》第14条涉毒信息网络竞合与第15条 `2016-04-11` 施行替代审查输入。 -/
@[legal_model] structure JiArt14And15GovernanceFacts where
  art287_1CyberCrimeTermMonths : Nat
  concurrentNarcoticsCrimeTermMonths : Nat
  bothCyberAndSubstantiveNarcoticsConstituted : Bool
  alsoVenueArt354TermMonths : Option Nat
  priorNormativeDocEffectiveYmd : Nat
  isRepealedFashi2000_13 : Bool
  inconsistentWithFashi2016_8 : Bool
  deriving DecidableEq, Repr

/-- 《法释〔2016〕8号》第14条与第12条第2款的罪数合并上限对比及第15条新旧解释替代输出。 -/
@[legal_model] structure JiArt14And15GovernanceResult where
  cyberConcurrenceMode : NarcoticsConcurrenceMode
  cyberEvaluatedCeilingMonths : Nat
  traffickingVenueEvaluatedCeilingMonths : Option Nat
  supersededByFashi2016_8 : Bool
  deriving DecidableEq, Repr

/-- 依《法释〔2016〕8号》第14条第2款（择一重罪 `max`）、第12条第2款（数罪并罚 `min (a + b) 240`）与第15条（`20160411` 施行废止与冲突替代）计算治理结论。 -/
@[legal_model] def evalJiArt14And15Governance (g : JiArt14And15GovernanceFacts) :
    JiArt14And15GovernanceResult :=
  let cyberCeiling :=
    if g.bothCyberAndSubstantiveNarcoticsConstituted then
      Nat.max g.art287_1CyberCrimeTermMonths g.concurrentNarcoticsCrimeTermMonths
    else
      g.art287_1CyberCrimeTermMonths
  let venueCumCeiling :=
    match g.alsoVenueArt354TermMonths with
    | some v => some (Nat.min (g.concurrentNarcoticsCrimeTermMonths + v) 240)
    | none => none
  let superseded :=
    g.isRepealedFashi2000_13 ||
    (decide (g.priorNormativeDocEffectiveYmd < 20160411) && g.inconsistentWithFashi2016_8)
  ⟨.singleHeavierCyberConcurrence, cyberCeiling, venueCumCeiling, superseded⟩

/-- 《法释〔2016〕8号》第14条涉毒信息网络择一重罪（对比第12条第2款贩毒容留数罪并罚）与第15条2016年4月11日施行废止替代模型。 -/
@[legal_model] def fashi2016_8Art14And15GovernanceModel : LegalModel (JiArt14And15GovernanceFacts → JiArt14And15GovernanceResult) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 14, "2"⟩, "实施刑法第二百八十七条之一、第二百八十七条之二规定的行为，同时构成贩卖毒品罪、非法买卖制毒物品罪、传授犯罪方法罪等犯罪的，依照处罚较重的规定定罪处罚。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 14, "1"⟩, "利用信息网络，设立用于实施传授制造毒品、非法生产制毒物品的方法，贩卖毒品，非法买卖制毒物品或者组织他人吸食、注射毒品等违法犯罪活动的网站、通讯群组，或者发布实施前述违法犯罪活动的信息，情节严重的，应当依照刑法第二百八十七条之一的规定，以非法利用信息网络罪定罪处罚。"⟩, .relatedProvision, "第14条第1款设立涉毒违法犯罪网站、通讯群组或发布信息按非法利用信息网络罪定罪处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 12, "2"⟩, "向他人贩卖毒品后又容留其吸食、注射毒品，或者容留他人吸食、注射毒品并向其贩卖毒品，符合前款规定的容留他人吸毒罪的定罪条件的，以贩卖毒品罪和容留他人吸毒罪数罪并罚。"⟩, .relatedProvision, "第12条第2款贩卖毒品并容留吸毒实行数罪并罚。"⟩,
       ⟨⟨⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 15, "1"⟩, "本解释自2016年4月11日起施行。《最高人民法院关于审理毒品案件定罪量刑标准有关问题的解释》（法释〔2000〕13号）同时废止；之前发布的司法解释和规范性文件与本解释不一致的，以本解释为准。"⟩, .relatedProvision, "第15条自2016年4月11日起施行，《法释〔2000〕13号》同时废止，此前不一致解释以本解释为准。"⟩ ]
     conclusion := "涉毒信息网络犯罪同时构成贩毒、非法买卖制毒物品等罪的按处罚较重规定择一重罪（上限max），严格区别于贩毒又容留吸毒的数罪并罚（上限min(t+v,240)）；20160411起废止法释〔2000〕13号并替代此前不一致文件。"
     scopeNote := "总和刑期不满三十五年时有期徒刑数罪并罚最高不超过二十年（240个月，总则第69条）。" },
   evalJiArt14And15Governance⟩

private theorem fashi2016_8Art14And15GovernanceModel_anchor :
    fashi2016_8Art14And15GovernanceModel.provision = ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 14, "2"⟩ ∧
    fashi2016_8Art14And15GovernanceModel.supporting.map (·.provision) = [
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 14, "1"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 12, "2"⟩,
      ⟨.pending "fashi_2016_8" "最高人民法院关于审理毒品犯罪案件适用法律若干问题的解释", "2016-04-11", 15, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 21（第355条 × 《解释》第13条管制麻精药品从业人员 `50% / 100%` 轻刑优待与牟利/向毒贩提供转第347条分流定理）：
1. 适格从业人员在非牟利且非向走私贩毒分子提供时：`299,999,999` 单位（不足数量较大50%）无其他情节不出罪，`300,000,000` 单位（恰好50%，如海洛因当量 `5,000` mg）入第355条基础档（`0–36` 个月或拘役，法定不含管制），`600,000,000` 单位（100%数量较大）或 `50%` 叠加向未成年人提供升入 `36–84` 个月；
2. 一旦具有**牟利目的**（`forProfitMotive = true`）、**向走私贩毒分子提供**或**非适格从业人员**，只要 `activeIngredientUnits ≥ 1`，一律剥夺第355条优待并转入第347条（`.routedToArt347Trafficking`）！ -/
theorem art355_controlled_practitioner_vs_art347_routing_iff
    (f : Art355ControlledSupplyFacts)
    (hconf : f.illegalSupplyConfirmed = .established) :
    ((!f.isAuthorizedControlledPharmaPractitioner ||
      f.suppliedToDrugSmugglerOrTrafficker || f.forProfitMotive) = true →
      1 ≤ f.activeIngredientUnits →
      (art355ControlledSupplyModel.expected f).1 = some .routedToArt347Trafficking) ∧
    (art355ControlledSupplyModel.expected
      { illegalSupplyConfirmed := .established, isAuthorizedControlledPharmaPractitioner := true,
        suppliedToDrugSmugglerOrTrafficker := false, forProfitMotive := false,
        activeIngredientUnits := 299_999_999, adminPenaltyWithinTwoYears := false,
        multipleRecipientsOrTimes := false, suppliedToMinorDrugUser := false,
        causedSeriousConsequences := false, otherArt13EntryPlot := false,
        otherArt13SeriousPlot := false, isUnitOffender := false }).1 = none ∧
    (art355ControlledSupplyModel.expected
      { illegalSupplyConfirmed := .established, isAuthorizedControlledPharmaPractitioner := true,
        suppliedToDrugSmugglerOrTrafficker := false, forProfitMotive := false,
        activeIngredientUnits := 300_000_000, adminPenaltyWithinTwoYears := false,
        multipleRecipientsOrTimes := false, suppliedToMinorDrugUser := false,
        causedSeriousConsequences := false, otherArt13EntryPlot := false,
        otherArt13SeriousPlot := false, isUnitOffender := false }) =
      (some .basicSupply0To36MonthsNoSurveillance, some .upToThreeYearsOrDetention, false) ∧
    (art355ControlledSupplyModel.expected
      { illegalSupplyConfirmed := .established, isAuthorizedControlledPharmaPractitioner := true,
        suppliedToDrugSmugglerOrTrafficker := false, forProfitMotive := false,
        activeIngredientUnits := 300_000_000, adminPenaltyWithinTwoYears := false,
        multipleRecipientsOrTimes := false, suppliedToMinorDrugUser := true,
        causedSeriousConsequences := false, otherArt13EntryPlot := false,
        otherArt13SeriousPlot := false, isUnitOffender := true }) =
      (some .seriousSupply36To84Months, some .threeToSevenYearsFixed, true) ∧
    (art355ControlledSupplyModel.expected
      { illegalSupplyConfirmed := .established, isAuthorizedControlledPharmaPractitioner := true,
        suppliedToDrugSmugglerOrTrafficker := false, forProfitMotive := true,
        activeIngredientUnits := 1, adminPenaltyWithinTwoYears := false,
        multipleRecipientsOrTimes := false, suppliedToMinorDrugUser := false,
        causedSeriousConsequences := false, otherArt13EntryPlot := false,
        otherArt13SeriousPlot := false, isUnitOffender := false }).1 =
      some .routedToArt347Trafficking := by
  refine ⟨?_, by decide, by decide, by decide, by decide⟩
  · intro hroute hpos
    cases hp : f.isAuthorizedControlledPharmaPractitioner <;>
      cases hs : f.suppliedToDrugSmugglerOrTrafficker <;>
      cases hm : f.forProfitMotive <;>
      simp_all [art355ControlledSupplyModel, evalArt355Supply]

/-- 定理 22（《法释〔2016〕8号》第14条涉毒网络择一重罪对第12条第2款贩毒容留数罪并罚的合并上限严格不等式与第15条 `20160411` 效力替代定理）：
1. 对任意在 `[6, 180]` 个月内的等值罪名组合 `(c, d)`（且 `c ≤ 180, d ≤ 180`），当 `v = c`（`6 ≤ c ≤ 60`）时，第14条第2款涉毒网络择一重罪上限 `max c d` 严格低于第12条第2款贩毒容留数罪并罚上限 `min (d + c) 240`（至少相差 `6` 个月）；
2. 第15条替代效力成立当且仅当目标为被明文废止的《法释〔2000〕13号》，或发布施行日期严格早于 `20160411`（`20160410` 替代而 `20160411` 不属“之前发布”）且内容与本解释不一致。 -/
theorem fashi2016_8_art14_cyber_concurrence_and_art15_temporal_supersession
    (c d : Nat) (hc6 : 6 ≤ c) (hc60 : c ≤ 60) (hd6 : 6 ≤ d) (hd180 : d ≤ 180)
    (g : JiArt14And15GovernanceFacts) :
    let res := fashi2016_8Art14And15GovernanceModel.expected
      ⟨c, d, true, some c, 20160410, false, true⟩
    (∃ cumMax,
      res.traffickingVenueEvaluatedCeilingMonths = some cumMax ∧
      res.cyberEvaluatedCeilingMonths + 6 ≤ cumMax) ∧
    ((fashi2016_8Art14And15GovernanceModel.expected g).supersededByFashi2016_8 = true ↔
      g.isRepealedFashi2000_13 = true ∨
      (g.priorNormativeDocEffectiveYmd < 20160411 ∧ g.inconsistentWithFashi2016_8 = true)) ∧
    (fashi2016_8Art14And15GovernanceModel.expected
      ⟨12, 24, true, none, 20160410, false, true⟩).supersededByFashi2016_8 = true ∧
    (fashi2016_8Art14And15GovernanceModel.expected
      ⟨12, 24, true, none, 20160411, false, true⟩).supersededByFashi2016_8 = false := by
  refine ⟨?_, ?_, by decide, by decide⟩
  · refine ⟨Nat.min (d + c) 240, rfl, ?_⟩
    simp [fashi2016_8Art14And15GovernanceModel, evalJiArt14And15Governance, Nat.max_def, Nat.min_def]
    split <;> split <;> omega
  · cases hr : g.isRepealedFashi2000_13 <;>
      by_cases ht : g.priorNormativeDocEffectiveYmd < 20160411 <;>
      cases hi : g.inconsistentWithFashi2016_8 <;>
      simp [fashi2016_8Art14And15GovernanceModel, evalJiArt14And15Governance, hr, ht, hi]

/-- 《刑法》分则第六章第七节（第347条至第355条）规定的全部十四项毒品犯罪罪名（用于精确刻画第356条前罪5罪闭集与后罪全节14罪的不对称结构）。 -/
@[legal_model, legal_non_action] inductive Section7NarcoticsOffence where
  | smugglingDrugs347
  | traffickingDrugs347
  | transportingDrugs347
  | manufacturingDrugs347
  | illegalPossession348
  | harboringDrugOffenders349
  | harboringDrugsOrProceeds349
  | precursorChemicals350
  | illegalPlantation351
  | uninactivatedSeedsSeedlings352
  | inducingInstigatingDeceiving353
  | forcingDrugUse353
  | providingDrugVenue354
  | illegalSupplyControlledPharma355
  deriving DecidableEq, Repr

@[legal_model] def section7NarcoticsOffences : LegalModel (List Section7NarcoticsOffence) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 356, "1"⟩, "因走私、贩卖、运输、制造、非法持有毒品罪被判过刑，又犯本节规定之罪的，从重处罚。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 349, "1"⟩, "包庇走私、贩卖、运输、制造毒品的犯罪分子的，为犯罪分子窝藏、转移、隐瞒毒品或者犯罪所得的财物的，处三年以下有期徒刑、拘役或者管制；情节严重的，处三年以上十年以下有期徒刑。"⟩, .relatedProvision, "第349条包庇毒品犯罪分子罪与窝藏、转移、隐瞒毒品、毒赃罪。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 350, "1"⟩, "违反国家规定，非法生产、买卖、运输醋酸酐、乙醚、三氯甲烷或者其他用于制造毒品的原料、配剂，或者携带上述物品进出境，情节较重的，处三年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金；情节特别严重的，处七年以上有期徒刑，并处罚金或者没收财产。"⟩, .relatedProvision, "第350条非法生产、买卖、运输制毒物品、走私制毒物品罪。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 351, "1"⟩, "非法种植罂粟、大麻等毒品原植物的，一律强制铲除。有下列情形之一的，处五年以下有期徒刑、拘役或者管制，并处罚金："⟩, .relatedProvision, "第351条非法种植毒品原植物罪。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 352, "1"⟩, "非法买卖、运输、携带、持有未经灭活的罂粟等毒品原植物种子或者幼苗，数量较大的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金。"⟩, .relatedProvision, "第352条非法买卖、运输、携带、持有毒品原植物种子、幼苗罪。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 353, "1"⟩, "引诱、教唆、欺骗他人吸食、注射毒品的，处三年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。"⟩, .relatedProvision, "第353条第1款引诱、教唆、欺骗他人吸毒罪。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 353, "2"⟩, "强迫他人吸食、注射毒品的，处三年以上十年以下有期徒刑，并处罚金。"⟩, .relatedProvision, "第353条第2款强迫他人吸毒罪。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 354, "1"⟩, "容留他人吸食、注射毒品的，处三年以下有期徒刑、拘役或者管制，并处罚金。"⟩, .relatedProvision, "第354条容留他人吸毒罪。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 355, "1"⟩, "依法从事生产、运输、管理、使用国家管制的麻醉药品、精神药品的人员，违反国家规定，向吸食、注射毒品的人提供国家规定管制的能够使人形成瘾癖的麻醉药品、精神药品的，处三年以下有期徒刑或者拘役，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。向走私、贩卖毒品的犯罪分子或者以牟利为目的，向吸食、注射毒品的人提供国家规定管制的能够使人形成瘾癖的麻醉药品、精神药品的，依照本法第三百四十七条的规定定罪处罚。"⟩, .relatedProvision, "第355条非法提供麻醉药品、精神药品罪。"⟩ ]
     conclusion := "第六章第七节共涵盖14项罪名；其中第356条“被判过刑”的前罪严格限于走私、贩卖、运输、制造、非法持有毒品罪5项，而后罪“又犯本节规定之罪”覆盖全部14项罪名（含容留他人吸毒罪等9项非前罪罪名）。"
     scopeNote := "第355条之一妨害兴奋剂管理罪系《刑法修正案（十一）》增设的体育竞赛管理罪名，不属于毒品再犯前罪5罪。" },
   [ .smugglingDrugs347, .traffickingDrugs347, .transportingDrugs347, .manufacturingDrugs347, .illegalPossession348, .harboringDrugOffenders349, .harboringDrugsOrProceeds349, .precursorChemicals350, .illegalPlantation351, .uninactivatedSeedsSeedlings352, .inducingInstigatingDeceiving353, .forcingDrugUse353, .providingDrugVenue354, .illegalSupplyControlledPharma355 ]⟩

@[legal_model] def section7NarcoticsOffencesMapping :
    LegalModel.EnumerationMapping section7NarcoticsOffences where
  entries := [
      ("走私", [.smugglingDrugs347]),
      ("贩卖", [.traffickingDrugs347]),
      ("运输", [.transportingDrugs347]),
      ("制造", [.manufacturingDrugs347]),
      ("非法持有毒品罪", [.illegalPossession348]),
      ("包庇走私、贩卖", [.harboringDrugOffenders349]),
      ("窝藏、转移、隐瞒毒品", [.harboringDrugsOrProceeds349]),
      ("制造毒品的原料、配剂", [.precursorChemicals350]),
      ("非法种植罂粟、大麻", [.illegalPlantation351]),
      ("种子或者幼苗", [.uninactivatedSeedsSeedlings352]),
      ("引诱、教唆、欺骗他人", [.inducingInstigatingDeceiving353]),
      ("强迫他人吸食、注射毒品", [.forcingDrugUse353]),
      ("容留他人吸食、注射毒品", [.providingDrugVenue354]),
      ("向吸食、注射毒品的人提供", [.illegalSupplyControlledPharma355]) ]

private theorem section7NarcoticsOffences_anchor :
    section7NarcoticsOffences.provision = ⟨.registered "cn_08_001", "2024-03-01", 356, "1"⟩ ∧
    section7NarcoticsOffences.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 349, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 350, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 351, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 352, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 353, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 353, "2"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 354, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 355, "1"⟩ ] ∧
    section7NarcoticsOffences.expected = [ .smugglingDrugs347, .traffickingDrugs347, .transportingDrugs347, .manufacturingDrugs347, .illegalPossession348, .harboringDrugOffenders349, .harboringDrugsOrProceeds349, .precursorChemicals350, .illegalPlantation351, .uninactivatedSeedsSeedlings352, .inducingInstigatingDeceiving353, .forcingDrugUse353, .providingDrugVenue354, .illegalSupplyControlledPharma355 ] := ⟨rfl, rfl, rfl⟩

/-- 《刑法》第65条（有期徒刑以上刑罚门槛）与第356条（“被判过刑”无刑种门槛）对比所需的六级刑种阶梯。 -/
@[legal_model, legal_non_action] inductive RecidivismPenaltyGrade where
  | standaloneFine
  | publicSurveillance
  | criminalDetention
  | fixedTermImprisonment
  | lifeImprisonment
  | deathPenalty
  deriving DecidableEq, Repr

@[legal_model] def recidivismPenaltyGrades : LegalModel (List RecidivismPenaltyGrade) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 347, "4"⟩, "走私、贩卖、运输、制造鸦片不满二百克、海洛因或者甲基苯丙胺不满十克或者其他少量毒品的，处三年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 352, "1"⟩, "非法买卖、运输、携带、持有未经灭活的罂粟等毒品原植物种子或者幼苗，数量较大的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金。"⟩, .relatedProvision, "第352条单处罚金刑种。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 65, "1"⟩, "被判处有期徒刑以上刑罚的犯罪分子，刑罚执行完毕或者赦免以后，在五年以内再犯应当判处有期徒刑以上刑罚之罪的，是累犯，应当从重处罚，但是过失犯罪和不满十八周岁的人犯罪的除外。"⟩, .relatedProvision, "第65条一般累犯要求前后罪均为有期徒刑以上刑罚。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 347, "2"⟩, "走私、贩卖、运输、制造毒品，有下列情形之一的，处十五年有期徒刑、无期徒刑或者死刑，并处没收财产："⟩, .relatedProvision, "第347条第2款无期徒刑与死刑。"⟩ ]
     conclusion := "刑种从单处罚金、管制、拘役至有期徒刑、无期徒刑、死刑共六级；第65条要求前后罪均在有期徒刑以上，而第356条“被判过刑”涵盖单处罚金、管制、拘役等一切刑罚。"
     scopeNote := "被免予刑事处罚的不属于第356条“被判过刑”。" },
   [ .standaloneFine, .publicSurveillance, .criminalDetention, .fixedTermImprisonment, .lifeImprisonment, .deathPenalty ]⟩

@[legal_model] def recidivismPenaltyGradesMapping :
    LegalModel.EnumerationMapping recidivismPenaltyGrades where
  entries := [
      ("单处罚金", [.standaloneFine]),
      ("管制", [.publicSurveillance]),
      ("拘役", [.criminalDetention]),
      ("有期徒刑以上刑罚", [.fixedTermImprisonment]),
      ("无期徒刑", [.lifeImprisonment]),
      ("死刑", [.deathPenalty]) ]

private theorem recidivismPenaltyGrades_anchor :
    recidivismPenaltyGrades.provision = ⟨.registered "cn_08_001", "2024-03-01", 347, "4"⟩ ∧
    recidivismPenaltyGrades.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 352, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 65, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 347, "2"⟩ ] ∧
    recidivismPenaltyGrades.expected = [ .standaloneFine, .publicSurveillance, .criminalDetention, .fixedTermImprisonment, .lifeImprisonment, .deathPenalty ] := ⟨rfl, rfl, rfl⟩

/-- 《刑法》第65条一般累犯与第356条毒品再犯的四象限竞合与适用分类。 -/
@[legal_model, legal_non_action] inductive RecidivismQuadrantDisposition where
  | neitherRecidivism
  | generalRecidivism65Only
  | narcoticsRecidivism356Only
  | general65AbsorbsNarcotics356NoDoubleCount
  deriving DecidableEq, Repr

@[legal_model] def recidivismQuadrantDispositions : LegalModel (List RecidivismQuadrantDisposition) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 356, "1"⟩, "因走私、贩卖、运输、制造、非法持有毒品罪被判过刑，又犯本节规定之罪的，从重处罚。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 65, "1"⟩, "被判处有期徒刑以上刑罚的犯罪分子，刑罚执行完毕或者赦免以后，在五年以内再犯应当判处有期徒刑以上刑罚之罪的，是累犯，应当从重处罚，但是过失犯罪和不满十八周岁的人犯罪的除外。"⟩, .relatedProvision, "第65条五年以内再犯有期徒刑以上刑罚之罪构成一般累犯应当从重处罚。"⟩ ]
     conclusion := "前后涉毒犯罪在（第65条一般累犯 × 第356条毒品再犯）上形成无加重、仅一般累犯、仅毒品再犯、累犯与毒品再犯竞合（适用累犯从重且不重复从重）四类完备互斥象限。"
     scopeNote := "同时符合第65条一般累犯和第356条毒品再犯的，依法认定为累犯适用从重处罚，不再援引毒品再犯作第二次重复从重评价。" },
   [ .neitherRecidivism, .generalRecidivism65Only, .narcoticsRecidivism356Only, .general65AbsorbsNarcotics356NoDoubleCount ]⟩

@[legal_model] def recidivismQuadrantDispositionsMapping :
    LegalModel.EnumerationMapping recidivismQuadrantDispositions where
  entries := [
      ("过失犯罪和不满十八周岁", [.neitherRecidivism]),
      ("五年以内再犯", [.generalRecidivism65Only]),
      ("又犯本节规定之罪", [.narcoticsRecidivism356Only]),
      ("是累犯，应当从重处罚", [.general65AbsorbsNarcotics356NoDoubleCount]) ]

private theorem recidivismQuadrantDispositions_anchor :
    recidivismQuadrantDispositions.provision = ⟨.registered "cn_08_001", "2024-03-01", 356, "1"⟩ ∧
    recidivismQuadrantDispositions.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 65, "1"⟩ ] ∧
    recidivismQuadrantDispositions.expected = [ .neitherRecidivism, .generalRecidivism65Only, .narcoticsRecidivism356Only, .general65AbsorbsNarcotics356NoDoubleCount ] := ⟨rfl, rfl, rfl⟩

/-- 判定刑种是否达到《刑法》第65条第1款“有期徒刑以上刑罚”门槛。 -/
@[legal_model] def isFixedTermOrHeavier : RecidivismPenaltyGrade → Bool
  | .fixedTermImprisonment | .lifeImprisonment | .deathPenalty => true
  | .standaloneFine | .publicSurveillance | .criminalDetention => false

/-- 判定前罪是否属于《刑法》第356条严格限缩列举的五种毒品犯罪（走私、贩卖、运输、制造、非法持有毒品罪）。 -/
@[legal_model] def isArt356EnumeratedPriorOffence : Section7NarcoticsOffence → Bool
  | .smugglingDrugs347
  | .traffickingDrugs347
  | .transportingDrugs347
  | .manufacturingDrugs347
  | .illegalPossession348 => true
  | .harboringDrugOffenders349
  | .harboringDrugsOrProceeds349
  | .precursorChemicals350
  | .illegalPlantation351
  | .uninactivatedSeedsSeedlings352
  | .inducingInstigatingDeceiving353
  | .forcingDrugUse353
  | .providingDrugVenue354
  | .illegalSupplyControlledPharma355 => false

/-- 《刑法》第356条毒品再犯 × 第65条一般累犯 × 第74条缓刑禁令 × 第81条第2款假释禁令综合比较输入。
时间间隔 `elapsedMonthsAfterCompletionOrPardon` 以整月计（5年 = `60` 个月，假释犯自假释期满之日起算）。 -/
@[legal_model] structure NarcoticsRecidivismComparisonFacts where
  priorSection7Offence : Option Section7NarcoticsOffence
  priorCriminalPenaltyActuallyImposed : Bool
  priorImposedGrade : RecidivismPenaltyGrade
  priorAgeAtLeast18 : Bool
  priorIntentional : Bool
  priorSentenceCompletedOrPardoned : Bool
  elapsedMonthsAfterCompletionOrPardon : Nat
  newSection7Offence : Section7NarcoticsOffence
  newWarrantedGrade : RecidivismPenaltyGrade
  newAgeAtLeast18 : Bool
  newIntentional : Bool
  isCrimeSyndicateRingleader : Bool
  isArt81Violent10YrPlusBarred : Bool
  deriving DecidableEq, Repr

/-- 第356条与第65、74、81条联合评估输出：
区分一般累犯标志、毒品再犯标志、四象限竞合归类、法定从重次数（`0` 或 `1`，绝不为 `2`）及缓刑/假释法定绝对禁止标志。 -/
@[legal_model] structure NarcoticsRecidivismAssessment where
  generalRecidivismArt65 : Bool
  narcoticsSpecialRecidivismArt356 : Bool
  quadrant : RecidivismQuadrantDisposition
  mandatoryHeavyPunishmentCount : Nat
  probationBarredUnderArt74 : Bool
  paroleBarredUnderArt81Para2 : Bool
  deriving DecidableEq, Repr

/-- 依《刑法》第65条第1—2款判定是否构成一般累犯（五年 = `60` 个月以内，含本数）。 -/
@[legal_model] def evalGeneralRecidivismArt65 (f : NarcoticsRecidivismComparisonFacts) : Bool :=
  f.priorCriminalPenaltyActuallyImposed &&
  f.priorAgeAtLeast18 &&
  f.priorIntentional &&
  f.newAgeAtLeast18 &&
  f.newIntentional &&
  isFixedTermOrHeavier f.priorImposedGrade &&
  isFixedTermOrHeavier f.newWarrantedGrade &&
  f.priorSentenceCompletedOrPardoned &&
  decide (f.elapsedMonthsAfterCompletionOrPardon ≤ 60)

/-- 依《刑法》第356条判定是否构成毒品再犯：
前罪须属于列举5罪且曾被判过刑（无有期徒刑门槛、无5年时间上限），后罪覆盖第六章第七节任一罪名。 -/
@[legal_model] def evalNarcoticsRecidivismArt356 (f : NarcoticsRecidivismComparisonFacts) : Bool :=
  let priorIs5 :=
    match f.priorSection7Offence with
    | some p => isArt356EnumeratedPriorOffence p
    | none => false
  priorIs5 && f.priorCriminalPenaltyActuallyImposed

/-- 联合核定第65条一般累犯、第356条毒品再犯、禁止双重从重及第74条缓刑/第81条假释法定禁令。 -/
@[legal_model] def evalNarcoticsRecidivismComparison
    (f : NarcoticsRecidivismComparisonFacts) : NarcoticsRecidivismAssessment :=
  let g65 := evalGeneralRecidivismArt65 f
  let s356 := evalNarcoticsRecidivismArt356 f
  let quad : RecidivismQuadrantDisposition :=
    if g65 && s356 then
      .general65AbsorbsNarcotics356NoDoubleCount
    else if g65 then
      .generalRecidivism65Only
    else if s356 then
      .narcoticsRecidivism356Only
    else
      .neitherRecidivism
  let heavyCount := if g65 || s356 then 1 else 0
  let probBar := g65 || f.isCrimeSyndicateRingleader
  let parBar := g65 || f.isArt81Violent10YrPlusBarred
  ⟨g65, s356, quad, heavyCount, probBar, parBar⟩

/-- 《刑法》第356条毒品再犯联读总则第65条一般累犯、第74条缓刑禁令与第81条第2款假释禁令的四象限非对称结构模型。 -/
@[legal_model] def art356RecidivismAsymmetryModel : LegalModel (NarcoticsRecidivismComparisonFacts → NarcoticsRecidivismAssessment) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 356, "1"⟩, "因走私、贩卖、运输、制造、非法持有毒品罪被判过刑，又犯本节规定之罪的，从重处罚。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 65, "1"⟩, "被判处有期徒刑以上刑罚的犯罪分子，刑罚执行完毕或者赦免以后，在五年以内再犯应当判处有期徒刑以上刑罚之罪的，是累犯，应当从重处罚，但是过失犯罪和不满十八周岁的人犯罪的除外。"⟩, .relatedProvision, "第65条第1款一般累犯有期徒刑以上刑种、五年期限及成年故意要件。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 65, "2"⟩, "前款规定的期限，对于被假释的犯罪分子，从假释期满之日起计算。"⟩, .relatedProvision, "第65条第2款假释犯五年期限自假释期满之日起计算。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 74, "1"⟩, "对于累犯和犯罪集团的首要分子，不适用缓刑。"⟩, .relatedProvision, "第74条对于累犯和犯罪集团的首要分子不适用缓刑。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 81, "2"⟩, "对累犯以及因故意杀人、强奸、抢劫、绑架、放火、爆炸、投放危险物质或者有组织的暴力性犯罪被判处十年以上有期徒刑、无期徒刑的犯罪分子，不得假释。"⟩, .relatedProvision, "第81条第2款对累犯及特定十年以上暴力犯罪分子不得假释。"⟩,
       ⟨⟨⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩, "本法所称以上、以下、以内，包括本数。"⟩, .relatedProvision, "第99条五年以内包括本数（60个月）。"⟩ ]
     conclusion := "第356条毒品再犯前罪限5罪、后罪扩及全节14罪，且突破第65条有期徒刑门槛与5年（60个月）期限；二者竞合时适用累犯从重且禁止双重重复评价（从重次数恒≤1）；第74条不适用缓刑与第81条不得假释仅针对累犯（及首要分子/暴力重罪），不自动剥夺纯毒品再犯的缓刑与假释资格。"
     scopeNote := "纯毒品再犯虽无第74条法定缓刑禁令，实务中仍须严格审查是否符合第72条悔罪表现与没有再犯罪危险等实质条件。" },
   evalNarcoticsRecidivismComparison⟩

private theorem art356RecidivismAsymmetryModel_anchor :
    art356RecidivismAsymmetryModel.provision = ⟨.registered "cn_08_001", "2024-03-01", 356, "1"⟩ ∧
    art356RecidivismAsymmetryModel.supporting.map (·.provision) = [
      ⟨.registered "cn_08_001", "2024-03-01", 65, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 65, "2"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 74, "1"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 81, "2"⟩,
      ⟨.registered "cn_08_001", "2024-03-01", 99, "1"⟩ ] := ⟨rfl, rfl⟩

/-- 定理 23（第356条毒品再犯“前罪严格限5罪、后罪覆盖全节14罪、无刑种下限且无5年时效上限”充要与不变性定理）：
1. 充要刻画：`narcoticsSpecialRecidivismArt356 = true` 当且仅当前罪属于第347条（走私/贩卖/运输/制造）或第348条（非法持有）5罪之一且曾被判过刑；
2. 前罪排除定理：若前罪仅为第354条**容留他人吸毒罪**（或第349、350、351、352、353、355条中任一非列举罪名），纵使后罪再犯第347条贩卖毒品罪，第356条亦**恒不成立**（`= false`）！
3. 后罪全覆盖定理：只要前罪为5罪之一且被判过刑，后罪犯第六章第七节**任意14罪之一** `newOff`（包括第354条容留他人吸毒罪！）均触发第356条法定从重；
4. 刑种与时间完全不变性：对任意间隔月数 `t₁, t₂`（例如刑满释放后 `121` 个月即逾10年）及任意前罪刑种 `g₁, g₂`（包括单处罚金、管制、拘役），第356条判定结果严格不变！ -/
theorem art356_narcotics_special_recidivism_iff
    (f : NarcoticsRecidivismComparisonFacts)
    (newOff : Section7NarcoticsOffence)
    (t₁ t₂ : Nat) (g₁ g₂ : RecidivismPenaltyGrade) :
    ((art356RecidivismAsymmetryModel.expected f).narcoticsSpecialRecidivismArt356 = true ↔
      (∃ p : Section7NarcoticsOffence,
        f.priorSection7Offence = some p ∧
        isArt356EnumeratedPriorOffence p = true) ∧
      f.priorCriminalPenaltyActuallyImposed = true) ∧
    (art356RecidivismAsymmetryModel.expected
      { f with priorSection7Offence := some .providingDrugVenue354 }).narcoticsSpecialRecidivismArt356 = false ∧
    (art356RecidivismAsymmetryModel.expected
      { f with priorSection7Offence := some .illegalPlantation351 }).narcoticsSpecialRecidivismArt356 = false ∧
    (art356RecidivismAsymmetryModel.expected
      { f with priorSection7Offence := some .precursorChemicals350 }).narcoticsSpecialRecidivismArt356 = false ∧
    (art356RecidivismAsymmetryModel.expected
      { f with priorSection7Offence := some .traffickingDrugs347,
               priorCriminalPenaltyActuallyImposed := true,
               newSection7Offence := newOff }).narcoticsSpecialRecidivismArt356 = true ∧
    (art356RecidivismAsymmetryModel.expected
      { f with elapsedMonthsAfterCompletionOrPardon := t₁,
               priorImposedGrade := g₁ }).narcoticsSpecialRecidivismArt356 =
    (art356RecidivismAsymmetryModel.expected
      { f with elapsedMonthsAfterCompletionOrPardon := t₂,
               priorImposedGrade := g₂ }).narcoticsSpecialRecidivismArt356 := by
  refine ⟨?_, rfl, rfl, rfl, rfl, rfl⟩
  · cases hp : f.priorSection7Offence with
    | none => simp [art356RecidivismAsymmetryModel, evalNarcoticsRecidivismComparison,
        evalNarcoticsRecidivismArt356, hp]
    | some p =>
      cases he : isArt356EnumeratedPriorOffence p <;>
        cases hc : f.priorCriminalPenaltyActuallyImposed <;>
        simp [art356RecidivismAsymmetryModel, evalNarcoticsRecidivismComparison,
          evalNarcoticsRecidivismArt356, hp, he, hc]

/-- 定理 24（第356条毒品再犯与第65条一般累犯的四象限双向独立性、`60/61` 个月时效边界与竞合禁止双重从重定理）：
1. 四象限非空双向独立：
   - `(true, false)` **仅一般累犯、非毒品再犯**：前罪为第354条容留他人吸毒罪（被判有期徒刑），刑满36个月内再犯第354条（应判有期徒刑）；
   - `(false, true)` **仅毒品再犯、非一般累犯**：前罪为第348条非法持有毒品罪（被判拘役，或有期徒刑刑满后第 `61` / `121` 个月），后罪犯第354条容留他人吸毒罪；
   - `(true, true)` **一般累犯与毒品再犯同时成立**：前罪为第347条贩卖毒品罪（有期徒刑），刑满 `60` 个月（恰满5年含本数）内再犯第354条（应判有期徒刑）；
   - `(false, false)` **二者均不成立**：前罪为第354条容留吸毒罪（有期徒刑），刑满 `61` 个月后再犯第354条；
2. 禁止双重重复从重：对一切案件 `f`，`mandatoryHeavyPunishmentCount ≤ 1`，且在 `(true, true)` 竞合象限内精确归入 `.general65AbsorbsNarcotics356NoDoubleCount` 并保持 `mandatoryHeavyPunishmentCount = 1`（绝不双重叠加为 `2`）！ -/
theorem art356_vs_art65_four_quadrant_asymmetry
    (f : NarcoticsRecidivismComparisonFacts) :
    let baseAdultFixed : NarcoticsRecidivismComparisonFacts :=
      { priorSection7Offence := some .traffickingDrugs347
        priorCriminalPenaltyActuallyImposed := true
        priorImposedGrade := .fixedTermImprisonment
        priorAgeAtLeast18 := true
        priorIntentional := true
        priorSentenceCompletedOrPardoned := true
        elapsedMonthsAfterCompletionOrPardon := 36
        newSection7Offence := .providingDrugVenue354
        newWarrantedGrade := .fixedTermImprisonment
        newAgeAtLeast18 := true
        newIntentional := true
        isCrimeSyndicateRingleader := false
        isArt81Violent10YrPlusBarred := false }
    (let r := art356RecidivismAsymmetryModel.expected
        { baseAdultFixed with priorSection7Offence := some .providingDrugVenue354 }
     r.generalRecidivismArt65 = true ∧ r.narcoticsSpecialRecidivismArt356 = false ∧
     r.quadrant = .generalRecidivism65Only ∧ r.mandatoryHeavyPunishmentCount = 1) ∧
    (let r := art356RecidivismAsymmetryModel.expected
        { baseAdultFixed with priorSection7Offence := some .illegalPossession348,
                              priorImposedGrade := .criminalDetention }
     r.generalRecidivismArt65 = false ∧ r.narcoticsSpecialRecidivismArt356 = true ∧
     r.quadrant = .narcoticsRecidivism356Only ∧ r.mandatoryHeavyPunishmentCount = 1) ∧
    (let r := art356RecidivismAsymmetryModel.expected
        { baseAdultFixed with elapsedMonthsAfterCompletionOrPardon := 121 }
     r.generalRecidivismArt65 = false ∧ r.narcoticsSpecialRecidivismArt356 = true ∧
     r.quadrant = .narcoticsRecidivism356Only) ∧
    (let r := art356RecidivismAsymmetryModel.expected
        { baseAdultFixed with elapsedMonthsAfterCompletionOrPardon := 60 }
     r.generalRecidivismArt65 = true ∧ r.narcoticsSpecialRecidivismArt356 = true ∧
     r.quadrant = .general65AbsorbsNarcotics356NoDoubleCount ∧
     r.mandatoryHeavyPunishmentCount = 1) ∧
    (let r := art356RecidivismAsymmetryModel.expected
        { baseAdultFixed with priorSection7Offence := some .providingDrugVenue354,
                              elapsedMonthsAfterCompletionOrPardon := 61 }
     r.generalRecidivismArt65 = false ∧ r.narcoticsSpecialRecidivismArt356 = false ∧
     r.quadrant = .neitherRecidivism ∧ r.mandatoryHeavyPunishmentCount = 0) ∧
    (art356RecidivismAsymmetryModel.expected f).mandatoryHeavyPunishmentCount ≤ 1 ∧
    (((art356RecidivismAsymmetryModel.expected f).generalRecidivismArt65 = true ∧
      (art356RecidivismAsymmetryModel.expected f).narcoticsSpecialRecidivismArt356 = true) ↔
      (art356RecidivismAsymmetryModel.expected f).quadrant =
        .general65AbsorbsNarcotics356NoDoubleCount) := by
  refine ⟨by decide, by decide, by decide, by decide, by decide, ?_, ?_⟩
  · cases hg : evalGeneralRecidivismArt65 f <;>
      cases hs : evalNarcoticsRecidivismArt356 f <;>
      simp [art356RecidivismAsymmetryModel, evalNarcoticsRecidivismComparison, hg, hs]
  · cases hg : evalGeneralRecidivismArt65 f <;>
      cases hs : evalNarcoticsRecidivismArt356 f <;>
      simp [art356RecidivismAsymmetryModel, evalNarcoticsRecidivismComparison, hg, hs]

/-- 定理 25（第74条缓刑法定禁令与第81条第2款假释法定禁令仅绑定“第65条累犯”而不剥夺“纯第356条毒品再犯”资格的非对称定理）：
对任意案件 `f`：
1. 第74条缓刑法定禁止 `probationBarredUnderArt74 = true` 当且仅当构成第65条一般累犯或属犯罪集团首要分子；
2. 第81条第2款假释法定禁止 `paroleBarredUnderArt81Para2 = true` 当且仅当构成第65条一般累犯或属第81条第2款特定十年以上暴力犯罪；
3. **关键实务推论**：当行为人构成第356条**纯毒品再犯**（`narcoticsSpecialRecidivismArt356 = true` 但因前罪为拘役/管制或刑满逾60个月而不构成第65条一般累犯 `generalRecidivismArt65 = false`），且非集团首要分子或暴力十年以上重犯时，一方面**必须从重处罚**（`mandatoryHeavyPunishmentCount = 1`），另一方面**不受第74条缓刑禁令与第81条假释禁令的法定排除**（`probationBarredUnderArt74 = false ∧ paroleBarredUnderArt81Para2 = false`）！ -/
theorem art356_probation_and_parole_bar_asymmetry
    (f : NarcoticsRecidivismComparisonFacts) :
    ((art356RecidivismAsymmetryModel.expected f).probationBarredUnderArt74 = true ↔
      (art356RecidivismAsymmetryModel.expected f).generalRecidivismArt65 = true ∨
      f.isCrimeSyndicateRingleader = true) ∧
    ((art356RecidivismAsymmetryModel.expected f).paroleBarredUnderArt81Para2 = true ↔
      (art356RecidivismAsymmetryModel.expected f).generalRecidivismArt65 = true ∨
      f.isArt81Violent10YrPlusBarred = true) ∧
    ((art356RecidivismAsymmetryModel.expected f).narcoticsSpecialRecidivismArt356 = true →
      (art356RecidivismAsymmetryModel.expected f).generalRecidivismArt65 = false →
      f.isCrimeSyndicateRingleader = false →
      f.isArt81Violent10YrPlusBarred = false →
      (art356RecidivismAsymmetryModel.expected f).mandatoryHeavyPunishmentCount = 1 ∧
      (art356RecidivismAsymmetryModel.expected f).probationBarredUnderArt74 = false ∧
      (art356RecidivismAsymmetryModel.expected f).paroleBarredUnderArt81Para2 = false) := by
  refine ⟨?_, ?_, ?_⟩
  · cases hg : evalGeneralRecidivismArt65 f <;>
      cases hr : f.isCrimeSyndicateRingleader <;>
      simp [art356RecidivismAsymmetryModel, evalNarcoticsRecidivismComparison, hg, hr]
  · cases hg : evalGeneralRecidivismArt65 f <;>
      cases hv : f.isArt81Violent10YrPlusBarred <;>
      simp [art356RecidivismAsymmetryModel, evalNarcoticsRecidivismComparison, hg, hv]
  · intro hs hg hr hv
    cases h65 : evalGeneralRecidivismArt65 f <;>
      cases h356 : evalNarcoticsRecidivismArt356 f <;>
      simp_all [art356RecidivismAsymmetryModel, evalNarcoticsRecidivismComparison]

/-- 实务典型场景综合校准验证：
1. 混合贩卖 `6,000` mg 海洛因（60%）与 `5` mg 二氢埃托啡（250%）合计 `1,860,000,000` 单位，落入第347条第3款“数量较大”档（`84–180` 个月 + 罚金）；
2. 非法种植罂粟 `800` 株在收获前自动铲除的，虽构罪但享第351条第3款免除处罚资格且无须行政强制铲除；
3. 因非法持有毒品罪被判处拘役、刑满8年（96个月）后容留3人吸毒的，构成第356条毒品再犯（法定从重1次）但不构成第65条一般累犯，不触发第74条缓刑法定禁令。 -/
private theorem typicalCase_narcotics_multiDrug_harvestCutoff_and_art356_calibration :
    let mixedCase : Art347CaseFacts :=
      { coreConduct := .trafficking
        conductConfirmed := .established
        portfolio := ⟨[⟨.heroin, 6_000, true⟩], [⟨.dihydroetorphine, 5, true⟩]⟩
        specialTopPlots := (⟨.negated, none, .negated, .negated, 0, 0, .negated, .negated, .negated⟩ : Art347Para2SpecialPlotFacts)
        smallSeriousTrigger := none
        nearThreshold70PctAggravated := false
        isUnitOffender := false
        usedOrInstigatedMinor := false
        soldToMinor := false }
    let poppyPreHarvest : Art351PlantationFacts :=
      { illegalPlantingConfirmed := .established
        opiumPoppyPlants := 800
        cannabisPlants := 0
        ungerminatedPoppySqm := 0
        ungerminatedCannabisSqm := 0
        otherLargePlantConfirmed := false
        otherRelativelyLargePlantConfirmed := false
        replantedAfterPoliceHandling := false
        eradicationMode := .voluntarySelfEradication
        harvestStage := .beforeHarvest }
    let art356After8Yrs : NarcoticsRecidivismComparisonFacts :=
      { priorSection7Offence := some .illegalPossession348
        priorCriminalPenaltyActuallyImposed := true
        priorImposedGrade := .criminalDetention
        priorAgeAtLeast18 := true
        priorIntentional := true
        priorSentenceCompletedOrPardoned := true
        elapsedMonthsAfterCompletionOrPardon := 96
        newSection7Offence := .providingDrugVenue354
        newWarrantedGrade := .criminalDetention
        newAgeAtLeast18 := true
        newIntentional := true
        isCrimeSyndicateRingleader := false
        isArt81Violent10YrPlusBarred := false }
    (art347SentencingModel.expected mixedCase).sentencingBand =
      some .relativelyLarge84To180Months ∧
    (art351IllegalPlantationModel.expected poppyPreHarvest).para3PenaltyExemptionEligible = true ∧
    (art356RecidivismAsymmetryModel.expected art356After8Yrs) =
      ⟨false, true, .narcoticsRecidivism356Only, 1, false, false⟩ := by
  decide

end CnLaw.Semantics.Criminal.GeneralProvisions.NarcoticsOffences
