import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization
import CnLaw.Kernel.TimePeriod

/-!
# 《中华人民共和国刑法》破坏环境资源保护罪（污染环境、非法采矿、野生动植物、自然保护地与林木农用地犯罪）及两高司法解释模型

主法源：《中华人民共和国刑法》（2023-12-29 第十四届全国人大常委会第七次会议《中华人民共和国刑法修正案（十二）》修正、
2024-03-01 施行现行有效文本，`cn_08_001`，版别 `"2024-03-01"`）第一编总则第45条、第99条及第二编分则第六章第六节
破坏环境资源保护罪第338条、第341条、第342条、第342条之一、第343条、第344条、第345条、第346条（并关联竞合与下游转致条款
第229条、第285条、第286条、第312条）。
配套司法解释：
1. 《最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释》（原版文号 `法释〔2023〕7号`，2023-08-15 施行；
   经《最高人民法院、最高人民检察院关于修改〈最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释〉的决定》
   `法释〔2026〕4号` 修正并重新公布，该修正自 `2026-03-30` 起施行，重新公布文本未另编新文号；待登记标识 `fashi_2023_7`，
   修正重公布版别 `"2026-03-30"`、原版版别 `"2023-08-15"`，修改决定待登记标识 `fashi_2026_4`、版别 `"2026-03-30"`，第1条至第20条全文；
   其中第1条第7项、第6条、第10条第1款及新增第4款、第11条第2款及删除原第19条第2款均属 2026-03-30 修正内容，第10条对 2023-08-15 原版与 2026-03-30 修正版列明门槛分版核验）；
2. 《最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释》（`法释〔2016〕25号`，2016-12-01 施行，待登记标识 `fashi_2016_25`，版别 `"2016-12-01"`，第1条至第16条全文）。

阅读与核验导航：
1. **八档自由刑整月闭区间、第99条本数包含、第45条单罪十五年封顶与五类财产刑配置**：
   统一以整月（`1 年 = 12 个月`）刻画第六节环境资源犯罪及竞合罪名涉及的八档自由刑（`0..36` 不含管制、`0..36` 含管制、
   `36..84`、`0..60`、`60..120`、`60..180`、`84..180` 及 `120..180` 个月）与五类财产刑（无附加财产刑、主刑或单处罚金、
   并处或单处罚金、必并处罚金、并处罚金或者没收财产）。
2. **第338条污染环境罪《刑法修正案（十一）》三档量刑阶梯、重金属整数交叉相乘超标、水源中断三级行政跃升与农田伤亡阈值（《法释〔2023〕7号》第1至5、14至20条）**：
   以整数千克（`3 吨 = 3_000 kg`、`100 吨 = 100_000 kg`）、整数“分”（`30 万元 = 30_000_000 分`、`100 万元 = 100_000_000 分`）
   及无浮点整数交叉相乘（第一类重金属铅、汞、镉、铬、砷、铊、锑“超过标准三倍以上”即 `4 * limit ≤ actual`；第二类重金属镍、铜、锌、
   银、钒、锰、钴“超过标准十倍以上”即 `11 * limit ≤ actual`）精确刻画“严重污染环境”（`0..36` 个月）、“情节严重”（`36..84` 个月）
   与《刑法修正案（十一）》新增第三档“处七年以上有期徒刑，并处罚金”（`84..180` 个月）；证成集中式饮用水水源中断 `≥ 12` 小时在
   乡镇、县级城区、设区的市级城区（重点保护区域排污）间的三级量刑跃升，永久基本农田 `10` 亩对 `50` 亩（及公益林地 `≥ 50` 亩停留在
   第二档）的非对称边界，以及《法释〔2023〕7号》第4条进口固体废物损失衔接与第5条五项法定从重处罚情节。
3. **自动监测数据篡改竞合择一重、无证危废经营污染门禁与共同犯罪、生态环境修复三阶从宽与环保中介失范（第338条第2款、第229、285、286条 × 《法释〔2023〕7号》第6至12、18条）**：
   核验排污许可重点管理单位人员篡改、伪造自动监测数据或干扰自动监测设施同时构成第338条污染环境罪与第286条破坏计算机信息系统罪时
   “依照处罚较重的规定定罪处罚”的跨档位精确翻转（第一档 `0..36` 个月让位于第286条基本档 `0..60` 个月，第二档 `36..84` 个月反超第286条
   基本档，第三档 `84..180` 个月加罚金优于第286条加重档 `60..180` 个月）及第三方运维人员从重处罚；核验无危险废物经营许可证（含超范围）
   未造成环境污染不按非法经营罪定罪的出罪门禁与明知无证委托共同犯罪；核验积极履行生态环境修复责任从宽、免罚移送行政处分及环评监测中介
   第229条（`30 万元` 或数量较大加 `10 万元`）与机动车排放作弊程序工具第285条第3款分流。
4. **第343条非法采矿罪与破坏性采矿罪：保护性矿区 2:1 减半、5 倍升格、共生伴生矿豁免、河道海砂、劳务免责、初犯修复免罚非对称与第312条下游衔接（《法释〔2016〕25号》第1至16条）**：
   完整覆盖省级数额幅度（普通区域 `[10万元, 30万元]`、国家规划矿区/特定矿种/禁采区禁采期 `[5万元, 15万元]`，基准线 `10_000_000` 分对
   `5_000_000` 分的 `2:1` 减半及 `5` 倍升格至 `50_000_000` 分对 `25_000_000` 分“情节特别严重”），破坏性采矿罪单档 `0..60` 个月加必并罚金
   （普通区域 `[50万元, 100万元]`、国家规划矿区/特定矿种 `[25万元, 50万元]`），超出许可证矿种时“共生、伴生矿种除外”豁免门禁，河道采砂防洪
   安全与海砂双证缺失及海岸线严重破坏入罪，第10条初犯退赃修复免罚对非法采矿“情节特别严重”的法定排斥与对破坏性采矿的容许非对称，
   第11条受雇劳务人员三项例外（利润分成、高额固定工资、前科处罚）及第7条事前通谋共犯与事后第312条掩饰隐瞒犯罪所得罪分流。
5. **野生动物三轨保护（含《刑法修正案（十一）》以食用为目的陆生野生动物罪）、农用地对自然保护地及重点保护植物与盗伐滥伐林木谱系（第341、342、342之一、344、345条）**：
   对比第341条第1款珍贵濒危野生动物三档重刑（最高 `120..180` 个月并处罚金或没收财产）同第341条第3款“以食用为目的”野外自然生长繁殖陆生
   野生动物单档 `0..36` 个月上限的 `144` 个月落差；对比第342条非法占用农用地“改变被占用土地用途”要件同第342条之一破坏自然保护地罪
   严格限定“国家公园、国家级自然保护区”场域及择一重竞合；对比第344条必并罚金、第345条第1款盗伐林木三档（最高 `84..180` 个月）同
   第345条第2款滥伐林木两档（最高封顶 `84` 个月，相差 `96` 个月）、第345条第3款“明知”门禁及第345条第4款国家级自然保护区盗伐滥伐法定从重。
6. **第346条全节单位犯罪双罚制与自然人 1:1 同标准铁律（第346条 × 《法释〔2023〕7号》第13条 × 《法释〔2016〕25号》第9条）**：
   证成单位犯本节第338条至第345条之罪一律实行对单位判处罚金、对直接负责的主管人员和其他直接责任人员依自然人完全相同定罪量刑标准（`1:1` 零倍差）追责的刚性规则。

模型边界：每次针对同一行为主体（自然人或单位直接责任人员）与同一环境资源违法事实进行三值逻辑（`.established` / `.negated` / `.undetermined`）、
精确整数（分、千克、亩、立方米、株、小时、人数）及公历日期区间（`CnLaw.TimePeriod.Ymd`）核验；专门性污染物鉴定规程、共同犯罪主从犯量刑调节及第69条数罪并罚合并刑期由专门模块另核。
-/

namespace CnLaw.Semantics.Criminal.GeneralProvisions.EnvironmentalAndResourceCrimes
open CnLaw CnLaw.Organization CnLaw.TimePeriod

@[legal_auxiliary "三值逻辑析取确证充要引理"]
private theorem or_established_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值逻辑析取否定充要引理"]
private theorem or_negated_iff (a b : FactStatus) :
    a.or b = .negated ↔ a = .negated ∧ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值逻辑合取否定充要引理"]
private theorem and_negated_iff (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值逻辑否定确证充要引理"]
private theorem not_established_iff (a : FactStatus) :
    a.not = .established ↔ a = .negated := by
  cases a <;> decide

@[legal_auxiliary "布尔转三值确证充要引理"]
private theorem ofBool_established_iff (p : Prop) [Decidable p] :
    FactStatus.ofBool (decide p) = .established ↔ p := by
  by_cases hp : p <;> simp [FactStatus.ofBool, hp]

@[legal_auxiliary "布尔转三值否定充要引理"]
private theorem ofBool_negated_iff (p : Prop) [Decidable p] :
    FactStatus.ofBool (decide p) = .negated ↔ ¬p := by
  by_cases hp : p <;> simp [FactStatus.ofBool, hp]

/-! ## 一、环境资源犯罪八档自由刑、第99条本数包含、第45条十五年上限与五类财产刑配置 -/

/-- 第338条至第345条及关联竞合条款（第229、286条）涉及的八档自由刑幅度。 -/
@[legal_model, legal_non_action] inductive EnvCustodialTier where
  | upToThreeYearsOrDetention
  | upToThreeYearsDetentionOrSurveillance
  | threeToSevenYearsFixedTerm
  | upToFiveYearsOrDetention
  | fiveToTenYearsFixedTerm
  | fiveYearsOrMoreFixedTerm
  | sevenYearsOrMoreFixedTerm
  | tenYearsOrMoreFixedTerm
  deriving DecidableEq, Repr

@[legal_model] def envCustodialTiers :
    LegalModel (List EnvCustodialTier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 338 "1"
        "违反国家规定，排放、倾倒或者处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质，严重污染环境的，处三年以下有期徒刑或者拘役，并处或者单处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金；有下列情形之一的，处七年以上有期徒刑，并处罚金："
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 343 "1"
        "违反矿产资源法的规定，未取得采矿许可证擅自采矿，擅自进入国家规划矿区、对国民经济具有重要价值的矿区和他人矿区范围采矿，或者擅自开采国家规定实行保护性开采的特定矿种，情节严重的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；情节特别严重的，处三年以上七年以下有期徒刑，并处罚金。",
        .relatedProvision, "第343条第1款基本档为三年以下有期徒刑、拘役或者管制。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 341 "1"
        "非法猎捕、杀害国家重点保护的珍贵、濒危野生动物的，或者非法收购、运输、出售国家重点保护的珍贵、濒危野生动物及其制品的，处五年以下有期徒刑或者拘役，并处罚金；情节严重的，处五年以上十年以下有期徒刑，并处罚金；情节特别严重的，处十年以上有期徒刑，并处罚金或者没收财产。",
        .relatedProvision, "第341条第1款分设五年以下有期徒刑或者拘役、五年以上十年以下有期徒刑及十年以上有期徒刑三档。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 286 "1"
        "违反国家规定，对计算机信息系统功能进行删除、修改、增加、干扰，造成计算机信息系统不能正常运行，后果严重的，处五年以下有期徒刑或者拘役；后果特别严重的，处五年以上有期徒刑。",
        .relatedProvision, "第286条第1款加重档为五年以上有期徒刑。"⟩]
     methods := [.literal, .systematic]
     conclusion := "破坏环境资源保护罪及法定竞合罪名共涵盖三年以下（不含管制与含管制两类）、三至七年、五年以下、五至十年、五年以上、七年以上、十年以上有期徒刑八档自由刑。"
     scopeNote := "单罪有期徒刑封顶上限依总则第45条统一为十五年（180个整月）。" },
   [.upToThreeYearsOrDetention,
    .upToThreeYearsDetentionOrSurveillance,
    .threeToSevenYearsFixedTerm,
    .upToFiveYearsOrDetention,
    .fiveToTenYearsFixedTerm,
    .fiveYearsOrMoreFixedTerm,
    .sevenYearsOrMoreFixedTerm,
    .tenYearsOrMoreFixedTerm]⟩

@[legal_model] def envCustodialTierTerms :
    LegalModel.EnumerationMapping envCustodialTiers :=
  { entries := [
      ("处三年以下有期徒刑或者拘役", [.upToThreeYearsOrDetention]),
      ("有期徒刑、拘役或者管制", [.upToThreeYearsDetentionOrSurveillance]),
      ("处三年以上七年以下有期徒刑", [.threeToSevenYearsFixedTerm]),
      ("处五年以下有期徒刑或者拘役", [.upToFiveYearsOrDetention]),
      ("处五年以上十年以下有期徒刑", [.fiveToTenYearsFixedTerm]),
      ("处五年以上有期徒刑", [.fiveYearsOrMoreFixedTerm]),
      ("处七年以上有期徒刑", [.sevenYearsOrMoreFixedTerm]),
      ("处十年以上有期徒刑", [.tenYearsOrMoreFixedTerm])] }

/-- 破坏环境资源保护罪及竞合罪名涉及的五类财产刑配置。 -/
@[legal_model, legal_non_action] inductive EnvPropertyPenaltyMode where
  | noPropertyPenalty
  | principalOrStandaloneFine
  | concurrentOrStandaloneFine
  | mandatoryConcurrentFine
  | mandatoryFineOrConfiscation
  deriving DecidableEq, Repr

@[legal_model] def envPropertyPenaltyModes :
    LegalModel (List EnvPropertyPenaltyMode) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 341 "1"
        "非法猎捕、杀害国家重点保护的珍贵、濒危野生动物的，或者非法收购、运输、出售国家重点保护的珍贵、濒危野生动物及其制品的，处五年以下有期徒刑或者拘役，并处罚金；情节严重的，处五年以上十年以下有期徒刑，并处罚金；情节特别严重的，处十年以上有期徒刑，并处罚金或者没收财产。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 341 "2"
        "违反狩猎法规，在禁猎区、禁猎期或者使用禁用的工具、方法进行狩猎，破坏野生动物资源，情节严重的，处三年以下有期徒刑、拘役、管制或者罚金。",
        .relatedProvision, "第341条第2款非法狩猎罪配置三年以下有期徒刑、拘役、管制或者罚金（选择刑）。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 338 "1"
        "违反国家规定，排放、倾倒或者处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质，严重污染环境的，处三年以下有期徒刑或者拘役，并处或者单处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金；有下列情形之一的，处七年以上有期徒刑，并处罚金：",
        .relatedProvision, "第338条第1款基本档配置并处或者单处罚金，第二档与第三档均必并处罚金。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 286 "1"
        "违反国家规定，对计算机信息系统功能进行删除、修改、增加、干扰，造成计算机信息系统不能正常运行，后果严重的，处五年以下有期徒刑或者拘役；后果特别严重的，处五年以上有期徒刑。",
        .relatedProvision, "第286条破坏计算机信息系统罪不设附加财产刑。"⟩]
     methods := [.literal, .systematic]
     conclusion := "环境资源与监测竞合犯罪体系分设无财产刑、自由刑或单处罚金选择刑、并处或单处罚金、必并处罚金及并处罚金或没收财产五种财产刑模式。"
     scopeNote := "第346条单位犯罪对单位一律独立判处罚金。" },
   [.noPropertyPenalty,
    .principalOrStandaloneFine,
    .concurrentOrStandaloneFine,
    .mandatoryConcurrentFine,
    .mandatoryFineOrConfiscation]⟩

@[legal_model] def envPropertyPenaltyModeTerms :
    LegalModel.EnumerationMapping envPropertyPenaltyModes :=
  { entries := [
      ("后果严重的，处五年以下", [.noPropertyPenalty]),
      ("拘役、管制或者罚金", [.principalOrStandaloneFine]),
      ("并处或者单处罚金", [.concurrentOrStandaloneFine]),
      ("有期徒刑，并处罚金；", [.mandatoryConcurrentFine]),
      ("并处罚金或者没收财产", [.mandatoryFineOrConfiscation])] }

/-- 刑法分则第六章第六节建模涵盖的十二项破坏环境资源保护具体罪名条款。 -/
@[legal_model, legal_non_action] inductive Section6ResourceOffence where
  | environmentalPollution338
  | endangeredWildlife341Para1
  | illegalHunting341Para2
  | edibleWildTerrestrialWildlife341Para3
  | illegalOccupationAgriLand342
  | sabotagingProtectedNaturalArea342_1
  | illegalMining343Para1
  | destructiveMining343Para2
  | stateKeyProtectedPlants344
  | theftOfTrees345Para1
  | abusiveLogging345Para2
  | acquiringTransportingIllegalTimber345Para3
  deriving DecidableEq, Repr

@[legal_model] def section6ResourceOffences :
    LegalModel (List Section6ResourceOffence) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 346 "1"
        "单位犯本节第三百三十八条至第三百四十五条规定之罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照本节各该条的规定处罚。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 338 "1"
        "违反国家规定，排放、倾倒或者处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质，严重污染环境的，处三年以下有期徒刑或者拘役，并处或者单处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金；有下列情形之一的，处七年以上有期徒刑，并处罚金：",
        .relatedProvision, "第338条污染环境罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 341 "1"
        "非法猎捕、杀害国家重点保护的珍贵、濒危野生动物的，或者非法收购、运输、出售国家重点保护的珍贵、濒危野生动物及其制品的，处五年以下有期徒刑或者拘役，并处罚金；情节严重的，处五年以上十年以下有期徒刑，并处罚金；情节特别严重的，处十年以上有期徒刑，并处罚金或者没收财产。",
        .relatedProvision, "第341条第1款危害珍贵、濒危野生动物罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 341 "2"
        "违反狩猎法规，在禁猎区、禁猎期或者使用禁用的工具、方法进行狩猎，破坏野生动物资源，情节严重的，处三年以下有期徒刑、拘役、管制或者罚金。",
        .relatedProvision, "第341条第2款非法狩猎罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 341 "3"
        "违反野生动物保护管理法规，以食用为目的非法猎捕、收购、运输、出售第一款规定以外的在野外环境自然生长繁殖的陆生野生动物，情节严重的，依照前款的规定处罚。",
        .relatedProvision, "第341条第3款非法猎捕、收购、运输、出售陆生野生动物罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 342 "1"
        "违反土地管理法规，非法占用耕地、林地等农用地，改变被占用土地用途，数量较大，造成耕地、林地等农用地大量毁坏的，处五年以下有期徒刑或者拘役，并处或者单处罚金。",
        .relatedProvision, "第342条非法占用农用地罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 342 1) "1"
        "违反自然保护地管理法规，在国家公园、国家级自然保护区进行开垦、开发活动或者修建建筑物，造成严重后果或者有其他恶劣情节的，处五年以下有期徒刑或者拘役，并处或者单处罚金。",
        .relatedProvision, "第342条之一破坏自然保护地罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 343 "1"
        "违反矿产资源法的规定，未取得采矿许可证擅自采矿，擅自进入国家规划矿区、对国民经济具有重要价值的矿区和他人矿区范围采矿，或者擅自开采国家规定实行保护性开采的特定矿种，情节严重的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；情节特别严重的，处三年以上七年以下有期徒刑，并处罚金。",
        .relatedProvision, "第343条第1款非法采矿罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 343 "2"
        "违反矿产资源法的规定，采取破坏性的开采方法开采矿产资源，造成矿产资源严重破坏的，处五年以下有期徒刑或者拘役，并处罚金。",
        .relatedProvision, "第343条第2款破坏性采矿罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 344 "1"
        "违反国家规定，非法采伐、毁坏珍贵树木或者国家重点保护的其他植物的，或者非法收购、运输、加工、出售珍贵树木或者国家重点保护的其他植物及其制品的，处三年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。",
        .relatedProvision, "第344条危害国家重点保护植物罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 345 "1"
        "盗伐森林或者其他林木，数量较大的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；数量巨大的，处三年以上七年以下有期徒刑，并处罚金；数量特别巨大的，处七年以上有期徒刑，并处罚金。",
        .relatedProvision, "第345条第1款盗伐林木罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 345 "2"
        "违反森林法的规定，滥伐森林或者其他林木，数量较大的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；数量巨大的，处三年以上七年以下有期徒刑，并处罚金。",
        .relatedProvision, "第345条第2款滥伐林木罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 345 "3"
        "非法收购、运输明知是盗伐、滥伐的林木，情节严重的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；情节特别严重的，处三年以上七年以下有期徒刑，并处罚金。",
        .relatedProvision, "第345条第3款非法收购、运输盗伐、滥伐的林木罪。"⟩]
     methods := [.literal, .systematic]
     conclusion := "刑法第六章第六节自第338条至第345条涵盖环境污染、野生动物三轨、农用地、自然保护地、矿产双罪、重点保护植物及森林林木三罪共十二项核心罪名。"
     scopeNote := "第346条明确规定单位犯本节第338条至第345条规定之罪统一适用双罚制。" },
   [.environmentalPollution338,
    .endangeredWildlife341Para1,
    .illegalHunting341Para2,
    .edibleWildTerrestrialWildlife341Para3,
    .illegalOccupationAgriLand342,
    .sabotagingProtectedNaturalArea342_1,
    .illegalMining343Para1,
    .destructiveMining343Para2,
    .stateKeyProtectedPlants344,
    .theftOfTrees345Para1,
    .abusiveLogging345Para2,
    .acquiringTransportingIllegalTimber345Para3]⟩

@[legal_model] def section6ResourceOffenceTerms :
    LegalModel.EnumerationMapping section6ResourceOffences :=
  { entries := [
      ("严重污染环境的", [.environmentalPollution338]),
      ("珍贵、濒危野生动物的", [.endangeredWildlife341Para1]),
      ("违反狩猎法规", [.illegalHunting341Para2]),
      ("以食用为目的非法猎捕", [.edibleWildTerrestrialWildlife341Para3]),
      ("违反土地管理法规", [.illegalOccupationAgriLand342]),
      ("违反自然保护地管理法规", [.sabotagingProtectedNaturalArea342_1]),
      ("未取得采矿许可证擅自采矿", [.illegalMining343Para1]),
      ("采取破坏性的开采方法", [.destructiveMining343Para2]),
      ("非法采伐、毁坏珍贵树木", [.stateKeyProtectedPlants344]),
      ("盗伐森林或者其他林木", [.theftOfTrees345Para1]),
      ("滥伐森林或者其他林木", [.abusiveLogging345Para2]),
      ("明知是盗伐、滥伐的林木", [.acquiringTransportingIllegalTimber345Para3])] }

/-- 环境资源犯罪量刑裁决结构：罪名、自由刑档位、财产刑模式及法定从重处罚标记。 -/
@[legal_model] structure EnvSentenceBand where
  offence : Section6ResourceOffence
  custodial : EnvCustodialTier
  propertyPenalty : EnvPropertyPenaltyMode
  mandatoryHeavierWithinRange : Bool
  deriving DecidableEq, Repr

/-- 八档自由刑对应的整月数闭区间 `(下限整月, 上限整月)`；联读第99条“包括本数”与第45条单罪有期徒刑十五年（180个月）上限。 -/
@[legal_model] def envCustodialMonthBounds :
    LegalModel (EnvCustodialTier → Nat × Nat) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
        "本法所称以上、以下、以内，包括本数。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 45 "1"
        "有期徒刑的期限，除本法第五十条、第六十九条规定外，为六个月以上十五年以下。",
        .relatedProvision, "第45条确定单罪有期徒刑上限为十五年（180个月）。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 338 "1"
        "违反国家规定，排放、倾倒或者处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质，严重污染环境的，处三年以下有期徒刑或者拘役，并处或者单处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金；有下列情形之一的，处七年以上有期徒刑，并处罚金：",
        .relatedProvision, "第338条第1款分设三年以下（0..36个月）、三至七年（36..84个月）及七年以上（84..180个月）三档。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 341 "1"
        "非法猎捕、杀害国家重点保护的珍贵、濒危野生动物的，或者非法收购、运输、出售国家重点保护的珍贵、濒危野生动物及其制品的，处五年以下有期徒刑或者拘役，并处罚金；情节严重的，处五年以上十年以下有期徒刑，并处罚金；情节特别严重的，处十年以上有期徒刑，并处罚金或者没收财产。",
        .relatedProvision, "第341条第1款分设五年以下（0..60个月）、五至十年（60..120个月）及十年以上（120..180个月）三档。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 286 "1"
        "违反国家规定，对计算机信息系统功能进行删除、修改、增加、干扰，造成计算机信息系统不能正常运行，后果严重的，处五年以下有期徒刑或者拘役；后果特别严重的，处五年以上有期徒刑。",
        .relatedProvision, "第286条第1款加重档为五年以上有期徒刑（60..180个月）。"⟩]
     methods := [.literal, .systematic]
     conclusion := "依第99条本数包含规则与第45条十五年上限，八档自由刑精确映射为 [0,36]、[0,36]、[36,84]、[0,60]、[60,120]、[60,180]、[84,180] 与 [120,180] 整月闭区间。"
     scopeNote := "下限 0 个月涵盖单处罚金、管制或拘役折抵起点；有期徒刑下限自身依第45条为6个月。" },
   fun tier =>
     match tier with
     | .upToThreeYearsOrDetention => (0, 36)
     | .upToThreeYearsDetentionOrSurveillance => (0, 36)
     | .threeToSevenYearsFixedTerm => (36, 84)
     | .upToFiveYearsOrDetention => (0, 60)
     | .fiveToTenYearsFixedTerm => (60, 120)
     | .fiveYearsOrMoreFixedTerm => (60, 180)
     | .sevenYearsOrMoreFixedTerm => (84, 180)
     | .tenYearsOrMoreFixedTerm => (120, 180)⟩

/-- 判定拟宣告整月数是否落入给定自由刑档位的法定闭区间。 -/
@[legal_model] def envMonthsWithinTier :
    LegalModel (EnvCustodialTier → Nat → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 45 "1"
        "有期徒刑的期限，除本法第五十条、第六十九条规定外，为六个月以上十五年以下。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
        "本法所称以上、以下、以内，包括本数。",
        .relatedProvision, "第99条确立区间上下端点均包含本数。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 338 "1"
        "违反国家规定，排放、倾倒或者处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质，严重污染环境的，处三年以下有期徒刑或者拘役，并处或者单处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金；有下列情形之一的，处七年以上有期徒刑，并处罚金：",
        .relatedProvision, "第338条三档刑期在36个月与84个月端点处衔接，单罪上限封顶于180个月。"⟩]
     methods := [.literal, .systematic]
     conclusion := "宣告整月数合法当且仅当同时满足不低于该档下限且不高于该档上限。"
     scopeNote := "仅校验法定刑档位整月边界，缓刑或数罪并罚依总则另核。" },
   fun tier months =>
     let bounds := envCustodialMonthBounds.expected tier
     decide (bounds.1 ≤ months ∧ months ≤ bounds.2)⟩

/-- 定理 1：第99条本数包含与第45条单罪有期徒刑 180 个月上限在八档自由刑上的精确边界值。 -/
theorem art99_and_art45_envCustodialBounds_edges :
    envCustodialMonthBounds.expected .upToThreeYearsOrDetention = (0, 36) ∧
    envCustodialMonthBounds.expected .upToThreeYearsDetentionOrSurveillance = (0, 36) ∧
    envCustodialMonthBounds.expected .threeToSevenYearsFixedTerm = (36, 84) ∧
    envCustodialMonthBounds.expected .upToFiveYearsOrDetention = (0, 60) ∧
    envCustodialMonthBounds.expected .fiveToTenYearsFixedTerm = (60, 120) ∧
    envCustodialMonthBounds.expected .fiveYearsOrMoreFixedTerm = (60, 180) ∧
    envCustodialMonthBounds.expected .sevenYearsOrMoreFixedTerm = (84, 180) ∧
    envCustodialMonthBounds.expected .tenYearsOrMoreFixedTerm = (120, 180) := by
  decide

/-- 定理 2：八档自由刑整月闭区间判定的全称充要刻画及 ±1 整月临界点验证。 -/
theorem envMonthsWithinTier_iff :
    (∀ (tier : EnvCustodialTier) (months : Nat),
      envMonthsWithinTier.expected tier months = true ↔
        (envCustodialMonthBounds.expected tier).1 ≤ months ∧
        months ≤ (envCustodialMonthBounds.expected tier).2) ∧
    envMonthsWithinTier.expected .upToThreeYearsOrDetention 36 = true ∧
    envMonthsWithinTier.expected .upToThreeYearsOrDetention 37 = false ∧
    envMonthsWithinTier.expected .threeToSevenYearsFixedTerm 35 = false ∧
    envMonthsWithinTier.expected .threeToSevenYearsFixedTerm 36 = true ∧
    envMonthsWithinTier.expected .threeToSevenYearsFixedTerm 84 = true ∧
    envMonthsWithinTier.expected .threeToSevenYearsFixedTerm 85 = false ∧
    envMonthsWithinTier.expected .sevenYearsOrMoreFixedTerm 83 = false ∧
    envMonthsWithinTier.expected .sevenYearsOrMoreFixedTerm 84 = true ∧
    envMonthsWithinTier.expected .sevenYearsOrMoreFixedTerm 180 = true ∧
    envMonthsWithinTier.expected .sevenYearsOrMoreFixedTerm 181 = false ∧
    envMonthsWithinTier.expected .tenYearsOrMoreFixedTerm 119 = false ∧
    envMonthsWithinTier.expected .tenYearsOrMoreFixedTerm 120 = true := by
  refine ⟨?_, by decide, by decide, by decide, by decide, by decide, by decide,
          by decide, by decide, by decide, by decide, by decide, by decide⟩
  intro tier months
  simp [envMonthsWithinTier]

/-! ## 二、第338条污染环境罪三档量刑阶梯、重金属整数交叉相乘超标、水源中断三级行政层级与农田伤亡阈值（《法释〔2023〕7号》第1至5、14至20条） -/

/-- 《法释〔2023〕7号》第17条界定的刑法第338条四类“有毒物质”。 -/
@[legal_model, legal_non_action] inductive ToxicSubstanceCategory where
  | listedOrIdentifiedHazardousWaste
  | stockholmConventionPOPs
  | heavyMetalExceedingStandardPollutant
  | otherToxicEnvironmentPollutant
  deriving DecidableEq, Repr

@[legal_model] def toxicSubstanceCategories :
    LegalModel (List ToxicSubstanceCategory) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
        "2026-03-30", 17, "1"⟩,
        "下列物质应当认定为刑法第三百三十八条规定的“有毒物质”：\n（一）危险废物，是指列入国家危险废物名录，或者根据国家规定的危险废物鉴别标准和鉴别方法认定的，具有危险特性的固体废物；\n（二）《关于持久性有机污染物的斯德哥尔摩公约》附件所列物质；\n（三）重金属含量超过国家或者地方污染物排放标准的污染物；\n（四）其他具有毒性，可能污染环境的物质。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 15, "1"⟩,
          "对国家危险废物名录所列的废物，可以依据涉案物质的来源、产生过程、被告人供述、证人证言以及经批准或者备案的环境影响评价文件、排污许可证、排污登记表等证据，结合环境保护主管部门、公安机关等出具的书面意见作出认定。"⟩,
        .relatedProvision, "第15条第1款明确国家危险废物名录所列废物的证据认定路径。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 15, "2"⟩,
          "对于危险废物的数量，依据案件事实，综合被告人供述，涉案企业的生产工艺、物耗、能耗情况，以及经批准或者备案的环境影响评价文件等证据作出认定。"⟩,
        .relatedProvision, "第15条第2款明确危险废物数量的综合证据认定规则。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 16, "1"⟩,
          "对案件所涉的环境污染专门性问题难以确定的，依据鉴定机构出具的鉴定意见，或者国务院环境保护主管部门、公安部门指定的机构出具的报告，结合其他证据作出认定。"⟩,
        .relatedProvision, "第16条明确环境污染专门性问题的鉴定意见或指定机构报告认定规则。"⟩]
     methods := [.literal, .systematic]
     conclusion := "《法释〔2023〕7号》第17条将第338条“有毒物质”明确界定为危险废物、斯德哥尔摩公约持久性有机污染物、重金属超标污染物及其他毒性污染物质四类。"
     scopeNote := "结合第14至16条，环保行政监测数据、公安联合取样检测数据及指定机构报告均可作为刑事证据。" },
   [.listedOrIdentifiedHazardousWaste,
    .stockholmConventionPOPs,
    .heavyMetalExceedingStandardPollutant,
    .otherToxicEnvironmentPollutant]⟩

@[legal_model] def toxicSubstanceCategoryTerms :
    LegalModel.EnumerationMapping toxicSubstanceCategories :=
  { entries := [
      ("危险废物，是指列入国家", [.listedOrIdentifiedHazardousWaste]),
      ("斯德哥尔摩公约", [.stockholmConventionPOPs]),
      ("重金属含量超过国家", [.heavyMetalExceedingStandardPollutant]),
      ("其他具有毒性", [.otherToxicEnvironmentPollutant])] }

/-- 《法释〔2023〕7号》第1条第3项与第4项区分的两类超标重金属：
第一类（铅、汞、镉、铬、砷、铊、锑，超标 3 倍以上入罪）对第二类（镍、铜、锌、银、钒、锰、钴，超标 10 倍以上入罪）。 -/
@[legal_model, legal_non_action] inductive HeavyMetalClass where
  | classILeadMercuryCadmiumChromiumArsenicThalliumAntimony
  | classIINickelCopperZincSilverVanadiumManganeseCobalt
  deriving DecidableEq, Repr

@[legal_model] def heavyMetalClasses :
    LegalModel (List HeavyMetalClass) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
        "2026-03-30", 1, "1"⟩,
        "实施刑法第三百三十八条规定的行为，具有下列情形之一的，应当认定为“严重污染环境”：\n（一）在饮用水水源保护区、自然保护地核心保护区等依法确定的重点保护区域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质的；\n（二）非法排放、倾倒、处置危险废物三吨以上的；\n（三）排放、倾倒、处置含铅、汞、镉、铬、砷、铊、锑的污染物，超过国家或者地方污染物排放标准三倍以上的；\n（四）排放、倾倒、处置含镍、铜、锌、银、钒、锰、钴的污染物，超过国家或者地方污染物排放标准十倍以上的；\n（五）通过暗管、渗井、渗坑、裂隙、溶洞、灌注、非紧急情况下开启大气应急排放通道等逃避监管的方式排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质的；\n（六）二年内曾因在重污染天气预警期间，违反国家规定，超标排放二氧化硫、氮氧化物等实行排放总量控制的大气污染物受过二次以上行政处罚，又实施此类行为的；\n（七）实行排污许可重点管理的单位的人员，篡改、伪造自动监测数据或者干扰自动监测设施，排放化学需氧量、氨氮、总磷、总氮、二氧化硫、氮氧化物、颗粒物、挥发性有机物等国家规定自动监测的污染物的；\n（八）二年内曾因违反国家规定，排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质受过二次以上行政处罚，又实施此类行为的；\n（九）违法所得或者致使公私财产损失三十万元以上的；\n（十）致使乡镇集中式饮用水水源取水中断十二小时以上的；\n（十一）其他严重污染环境的情形。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 14, "1"⟩,
          "环境保护主管部门及其所属监测机构在行政执法过程中收集的监测数据，在刑事诉讼中可以作为证据使用。"⟩,
        .relatedProvision, "第14条第1款确认环保主管部门及其监测机构行政执法监测数据的刑事证据资格。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 14, "2"⟩,
          "公安机关单独或者会同环境保护主管部门，提取污染物样品进行检测获取的数据，在刑事诉讼中可以作为证据使用。"⟩,
        .relatedProvision, "第14条第2款确认公安机关单独或会同环保部门提取样品检测数据的刑事证据资格。"⟩]
     methods := [.literal]
     conclusion := "《法释〔2023〕7号》第1条第3、4项按毒性危害将14种重金属二分：第一类七种超标3倍以上入罪，第二类七种超标10倍以上入罪。"
     scopeNote := "浓度与排放标准统一按同量纲正整数（如微克/升）以交叉相乘精确核验，不采用浮点除法。" },
   [.classILeadMercuryCadmiumChromiumArsenicThalliumAntimony,
    .classIINickelCopperZincSilverVanadiumManganeseCobalt]⟩

@[legal_model] def heavyMetalClassTerms :
    LegalModel.EnumerationMapping heavyMetalClasses :=
  { entries := [
      ("铅、汞、镉、铬、砷、铊、锑", [.classILeadMercuryCadmiumChromiumArsenicThalliumAntimony]),
      ("镍、铜、锌、银、钒、锰、钴", [.classIINickelCopperZincSilverVanadiumManganeseCobalt])] }

/-- 《法释〔2023〕7号》第1条第5项列举的七类逃避监管排污方式。 -/
@[legal_model, legal_non_action] inductive RegulatoryEvasionMethod where
  | hiddenPipe
  | seepageWell
  | seepagePit
  | fissure
  | karstCave
  | pouringInjection
  | nonEmergencyAirBypassChannel
  deriving DecidableEq, Repr

@[legal_model] def regulatoryEvasionMethods :
    LegalModel (List RegulatoryEvasionMethod) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
        "2026-03-30", 1, "1"⟩,
        "实施刑法第三百三十八条规定的行为，具有下列情形之一的，应当认定为“严重污染环境”：\n（一）在饮用水水源保护区、自然保护地核心保护区等依法确定的重点保护区域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质的；\n（二）非法排放、倾倒、处置危险废物三吨以上的；\n（三）排放、倾倒、处置含铅、汞、镉、铬、砷、铊、锑的污染物，超过国家或者地方污染物排放标准三倍以上的；\n（四）排放、倾倒、处置含镍、铜、锌、银、钒、锰、钴的污染物，超过国家或者地方污染物排放标准十倍以上的；\n（五）通过暗管、渗井、渗坑、裂隙、溶洞、灌注、非紧急情况下开启大气应急排放通道等逃避监管的方式排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质的；\n（六）二年内曾因在重污染天气预警期间，违反国家规定，超标排放二氧化硫、氮氧化物等实行排放总量控制的大气污染物受过二次以上行政处罚，又实施此类行为的；\n（七）实行排污许可重点管理的单位的人员，篡改、伪造自动监测数据或者干扰自动监测设施，排放化学需氧量、氨氮、总磷、总氮、二氧化硫、氮氧化物、颗粒物、挥发性有机物等国家规定自动监测的污染物的；\n（八）二年内曾因违反国家规定，排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质受过二次以上行政处罚，又实施此类行为的；\n（九）违法所得或者致使公私财产损失三十万元以上的；\n（十）致使乡镇集中式饮用水水源取水中断十二小时以上的；\n（十一）其他严重污染环境的情形。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 20, "1"⟩,
          "本解释自2023年8月15日起施行。本解释施行后，《最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释》（法释〔2016〕29号）同时废止；之前发布的司法解释与本解释不一致的，以本解释为准。"⟩,
        .relatedProvision, "《法释〔2023〕7号》自2023年8月15日起施行并废止《法释〔2016〕29号》，将非紧急开启大气应急排放通道纳入明文列举。"⟩]
     methods := [.literal, .historical]
     conclusion := "第1条第5项明列暗管、渗井、渗坑、裂隙、溶洞、灌注及非紧急情况下开启大气应急排放通道七种典型逃避监管方式。"
     scopeNote := "须同时排放、倾倒、处置有放射性的废物、含传染病病原体的废物或有毒物质方触发该项。" },
   [.hiddenPipe,
    .seepageWell,
    .seepagePit,
    .fissure,
    .karstCave,
    .pouringInjection,
    .nonEmergencyAirBypassChannel]⟩

@[legal_model] def regulatoryEvasionMethodTerms :
    LegalModel.EnumerationMapping regulatoryEvasionMethods :=
  { entries := [
      ("暗管", [.hiddenPipe]),
      ("渗井", [.seepageWell]),
      ("渗坑", [.seepagePit]),
      ("裂隙", [.fissure]),
      ("溶洞", [.karstCave]),
      ("灌注", [.pouringInjection]),
      ("开启大气应急排放通道", [.nonEmergencyAirBypassChannel])] }

/-- 《法释〔2023〕7号》第1条第10项、第2条第5项与第3条第1项第1目构建的集中式饮用水水源取水中断12小时以上三级行政层级。 -/
@[legal_model, legal_non_action] inductive DrinkingWaterSourceLevel where
  | townshipCentralized
  | countyUrbanCentralized
  | prefecturalCityUrbanCentralized
  deriving DecidableEq, Repr

@[legal_model] def drinkingWaterSourceLevels :
    LegalModel (List DrinkingWaterSourceLevel) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
        "2026-03-30", 3, "1"⟩,
        "实施刑法第三百三十八条规定的行为，具有下列情形之一的，应当处七年以上有期徒刑，并处罚金：\n（一）在饮用水水源保护区、自然保护地核心保护区等依法确定的重点保护区域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质，具有下列情形之一的：\n1.致使设区的市级城区集中式饮用水水源取水中断十二小时以上的；\n2.造成自然保护地主要保护的生态系统严重退化，或者主要保护的自然景观损毁的；\n3.造成国家重点保护的野生动植物资源或者国家重点保护物种栖息地、生长环境严重破坏的；\n4.其他情节特别严重的情形。\n（二）向国家确定的重要江河、湖泊水域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质，具有下列情形之一的：\n1.造成国家确定的重要江河、湖泊水域生态系统严重退化的；\n2.造成国家重点保护的野生动植物资源严重破坏的；\n3.其他情节特别严重的情形。\n（三）致使永久基本农田五十亩以上基本功能丧失或者遭受永久性破坏的；\n（四）致使三人以上重伤、严重疾病，或者一人以上严重残疾、死亡的。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 1, "1"⟩,
          "实施刑法第三百三十八条规定的行为，具有下列情形之一的，应当认定为“严重污染环境”：\n（一）在饮用水水源保护区、自然保护地核心保护区等依法确定的重点保护区域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质的；\n（二）非法排放、倾倒、处置危险废物三吨以上的；\n（三）排放、倾倒、处置含铅、汞、镉、铬、砷、铊、锑的污染物，超过国家或者地方污染物排放标准三倍以上的；\n（四）排放、倾倒、处置含镍、铜、锌、银、钒、锰、钴的污染物，超过国家或者地方污染物排放标准十倍以上的；\n（五）通过暗管、渗井、渗坑、裂隙、溶洞、灌注、非紧急情况下开启大气应急排放通道等逃避监管的方式排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质的；\n（六）二年内曾因在重污染天气预警期间，违反国家规定，超标排放二氧化硫、氮氧化物等实行排放总量控制的大气污染物受过二次以上行政处罚，又实施此类行为的；\n（七）实行排污许可重点管理的单位的人员，篡改、伪造自动监测数据或者干扰自动监测设施，排放化学需氧量、氨氮、总磷、总氮、二氧化硫、氮氧化物、颗粒物、挥发性有机物等国家规定自动监测的污染物的；\n（八）二年内曾因违反国家规定，排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质受过二次以上行政处罚，又实施此类行为的；\n（九）违法所得或者致使公私财产损失三十万元以上的；\n（十）致使乡镇集中式饮用水水源取水中断十二小时以上的；\n（十一）其他严重污染环境的情形。"⟩,
        .relatedProvision, "第1条第10项：致使乡镇集中式饮用水水源取水中断十二小时以上属“严重污染环境”（第一档）。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 2, "1"⟩,
          "实施刑法第三百三十八条规定的行为，具有下列情形之一的，应当认定为“情节严重”：\n（一）在饮用水水源保护区、自然保护地核心保护区等依法确定的重点保护区域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质，造成相关区域的生态功能退化或者野生生物资源严重破坏的；\n（二）向国家确定的重要江河、湖泊水域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质，造成相关水域的生态功能退化或者水生生物资源严重破坏的；\n（三）非法排放、倾倒、处置危险废物一百吨以上的；\n（四）违法所得或者致使公私财产损失一百万元以上的；\n（五）致使县级城区集中式饮用水水源取水中断十二小时以上的；\n（六）致使永久基本农田、公益林地十亩以上，其他农用地二十亩以上，其他土地五十亩以上基本功能丧失或者遭受永久性破坏的；\n（七）致使森林或者其他林木死亡五十立方米以上，或者幼树死亡二千五百株以上的；\n（八）致使疏散、转移群众五千人以上的；\n（九）致使三十人以上中毒的；\n（十）致使一人以上重伤、严重疾病或者三人以上轻伤的；\n（十一）其他情节严重的情形。"⟩,
        .relatedProvision, "第2条第5项：致使县级城区集中式饮用水水源取水中断十二小时以上属“情节严重”（第二档）。"⟩]
     methods := [.literal, .systematic]
     conclusion := "同样取水中断12小时以上，按乡镇集中式、县级城区集中式、设区的市级城区集中式（重点保护区域排污）对应污染环境罪第一、二、三档。"
     scopeNote := "设区的市级城区集中式水源中断入第三档须满足第3条第1项重点保护区域排放放射性、传染病病原体废物或有毒物质前提。" },
   [.townshipCentralized,
    .countyUrbanCentralized,
    .prefecturalCityUrbanCentralized]⟩

@[legal_model] def drinkingWaterSourceLevelTerms :
    LegalModel.EnumerationMapping drinkingWaterSourceLevels :=
  { entries := [
      ("乡镇集中式饮用水水源", [.townshipCentralized]),
      ("县级城区集中式饮用水水源", [.countyUrbanCentralized]),
      ("设区的市级城区集中式", [.prefecturalCityUrbanCentralized])] }

/-- 《法释〔2023〕7号》第5条规定的五类污染环境、非法处置进口固体废物犯罪法定从重处罚情形。 -/
@[legal_model, legal_non_action] inductive PollutionAggravatingFactor where
  | obstructingInspectionBelowArt277
  | inOrNearDenselyPopulatedArea
  | duringEmergencyOrOrderedRectification
  | licensedHazardousWasteEnterpriseViolating
  | keyPermitEntityLackingDischargePermit
  deriving DecidableEq, Repr

@[legal_model] def pollutionAggravatingFactors :
    LegalModel (List PollutionAggravatingFactor) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
        "2026-03-30", 5, "1"⟩,
        "实施刑法第三百三十八条、第三百三十九条规定的犯罪行为，具有下列情形之一的，应当从重处罚：\n（一）阻挠环境监督检查或者突发环境事件调查，尚不构成妨害公务等犯罪的；\n（二）在医院、学校、居民区等人口集中地区及其附近，违反国家规定排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质的；\n（三）在突发环境事件处置期间或者被责令限期整改期间，违反国家规定排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质的；\n（四）具有危险废物经营许可证的企业违反国家规定排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质的；\n（五）实行排污许可重点管理的企业事业单位和其他生产经营者未依法取得排污许可证，排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质的。"⟩
     methods := [.literal]
     conclusion := "《法释〔2023〕7号》第5条明列阻挠检查尚不构成妨害公务、人口集中地区排污、突发事件或限期整改期间排污、持危废许可证企业违排、排污许可重点管理单位无证排污五项必从重情形。"
     scopeNote := "从重处罚在所对应的法定刑档位内从重裁量，不跨档升格主刑。" },
   [.obstructingInspectionBelowArt277,
    .inOrNearDenselyPopulatedArea,
    .duringEmergencyOrOrderedRectification,
    .licensedHazardousWasteEnterpriseViolating,
    .keyPermitEntityLackingDischargePermit]⟩

@[legal_model] def pollutionAggravatingFactorTerms :
    LegalModel.EnumerationMapping pollutionAggravatingFactors :=
  { entries := [
      ("阻挠环境监督检查", [.obstructingInspectionBelowArt277]),
      ("医院、学校、居民区", [.inOrNearDenselyPopulatedArea]),
      ("突发环境事件处置期间", [.duringEmergencyOrOrderedRectification]),
      ("具有危险废物经营许可证的企业", [.licensedHazardousWasteEnterpriseViolating]),
      ("未依法取得排污许可证", [.keyPermitEntityLackingDischargePermit])] }

/-- 第338条第1款《刑法修正案（十一）》确立的污染环境罪三档量刑阶梯。 -/
@[legal_model, legal_non_action] inductive Art338SeverityTier where
  | tier1SeriousPollutionUpTo3Y
  | tier2SeriousCircumstances3To7Y
  | tier3SevenYearsOrMore
  deriving DecidableEq, Repr

@[legal_model] def art338SeverityTiers :
    LegalModel (List Art338SeverityTier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 338 "1"
        "违反国家规定，排放、倾倒或者处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质，严重污染环境的，处三年以下有期徒刑或者拘役，并处或者单处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金；有下列情形之一的，处七年以上有期徒刑，并处罚金："
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 338 "1.1"
        "（一）在饮用水水源保护区、自然保护地核心保护区等依法确定的重点保护区域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质，情节特别严重的；",
        .relatedProvision, "重点保护区域排污情节特别严重升入第三档。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 338 "1.2"
        "（二）向国家确定的重要江河、湖泊水域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质，情节特别严重的；",
        .relatedProvision, "国家重要江河湖泊水域排污情节特别严重升入第三档。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 338 "1.3"
        "（三）致使大量永久基本农田基本功能丧失或者遭受永久性破坏的；",
        .relatedProvision, "致使大量永久基本农田基本功能丧失或遭受永久性破坏升入第三档。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 338 "1.4"
        "（四）致使多人重伤、严重疾病，或者致人严重残疾、死亡的。",
        .relatedProvision, "致使多人重伤、严重疾病或者致人严重残疾、死亡升入第三档。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第338条第1款分设“严重污染环境”（三年以下）、“情节严重”（三至七年）及四类特别严重实害（七年以上）三级递进量刑档位。"
     scopeNote := "具体量化标准由《法释〔2023〕7号》第1条、第2条、第3条逐档对应细化。" },
   [.tier1SeriousPollutionUpTo3Y,
    .tier2SeriousCircumstances3To7Y,
    .tier3SevenYearsOrMore]⟩

@[legal_model] def art338SeverityTierTerms :
    LegalModel.EnumerationMapping art338SeverityTiers :=
  { entries := [
      ("严重污染环境的，处三年以下", [.tier1SeriousPollutionUpTo3Y]),
      ("情节严重的，处三年以上", [.tier2SeriousCircumstances3To7Y]),
      ("处七年以上有期徒刑", [.tier3SevenYearsOrMore])] }

/-- 《法释〔2023〕7号》第19条第1至3款界定的违法所得、公私财产损失（含防止污染扩大、消除污染费用及应急监测费）与二年内行政处罚公历起止日期（首次行政处罚生效日与再实施日）。 -/
@[legal_model] structure PollutionEconomicAndWindowFacts where
  illegalRevenueReceivedFen : Nat
  illegalRevenueReceivableFen : Nat
  directPropertyDamageFen : Nat
  pollutionPreventionEliminationCostFen : Nat
  emergencyMonitoringFeeFen : Nat
  adminPenaltyWindowDates : Ymd × Ymd
  deriving DecidableEq, Repr

/-- 《法释〔2023〕7号》第5条五项从重处罚事实。 -/
@[legal_model] structure PollutionAggravationFacts where
  obstructingInspectionBelowArt277 : FactStatus
  inOrNearDenselyPopulatedArea : FactStatus
  duringEmergencyOrOrderedRectification : FactStatus
  licensedHazardousWasteEnterpriseViolating : FactStatus
  keyPermitEntityLackingDischargePermit : FactStatus
  deriving DecidableEq, Repr

/-- 第338条及《法释〔2023〕7号》第1至3条污染环境案件全量事实结构（质量按千克、金额按分、面积按亩、林木按立方米与株、水源中断按小时）。 -/
@[legal_model] structure Art338PollutionFacts where
  violatesStateRegulations : FactStatus
  dischargesRadioactiveInfectiousOrToxic : FactStatus
  inKeyProtectedZone : FactStatus
  inStateMajorRiverOrLake : FactStatus
  illegalHazardousWasteKg : Nat
  classIHeavyMetalLimit : Nat
  classIHeavyMetalActual : Nat
  classIIHeavyMetalLimit : Nat
  classIIHeavyMetalActual : Nat
  hasRegulatoryEvasionMethod : FactStatus
  inHeavyPollutionWeatherAlert : FactStatus
  exceedsTotalControlledAirPollutant : FactStatus
  priorWeatherAlertAdminPenalties : Nat
  isKeyDischargePermitUnitStaff : FactStatus
  tampersOrInterferesAutoMonitoring : FactStatus
  dischargesAutoMonitoredPollutant : FactStatus
  priorToxicDischargeAdminPenalties : Nat
  economics : PollutionEconomicAndWindowFacts
  waterInterruptionLevel : Option DrinkingWaterSourceLevel
  waterInterruptionHours : Nat
  keyZoneEcoDegradationOrSevereWildlifeDamage : FactStatus
  majorWaterEcoDegradationOrSevereAquaticDamage : FactStatus
  keyZoneMainEcosystemSevereDegradationOrLandscapeDestroyed : FactStatus
  keyZoneStateProtectedSpeciesOrHabitatSeverelyDestroyed : FactStatus
  keyZoneOtherEspeciallySerious : FactStatus
  majorWaterEcosystemSevereDegradation : FactStatus
  majorWaterStateProtectedSpeciesSeverelyDestroyed : FactStatus
  majorWaterOtherEspeciallySerious : FactStatus
  permanentBasicFarmlandDestroyedMu : Nat
  publicWelfareForestDestroyedMu : Nat
  otherAgriLandDestroyedMu : Nat
  otherLandDestroyedMu : Nat
  forestTreesDeadCubicMeters : Nat
  saplingsDeadCount : Nat
  evacuatedRelocatedPeople : Nat
  poisonedPeople : Nat
  minorInjuries : Nat
  seriousInjuriesOrIllnesses : Nat
  severeDisabilitiesOrDeaths : Nat
  otherSeriousPollution : FactStatus
  otherSeriousCircumstances : FactStatus
  aggravation : PollutionAggravationFacts
  deriving DecidableEq, Repr

/-- 《法释〔2023〕7号》第1条第3、4项重金属浓度超标倍数纯整数交叉相乘核验：
“超过标准三倍以上”等价于 `(actual - limit) ≥ 3 * limit` 即 `4 * limit ≤ actual`（`limit > 0`）；
“超过标准十倍以上”等价于 `(actual - limit) ≥ 10 * limit` 即 `11 * limit ≤ actual`（`limit > 0`）。 -/
@[legal_model] def heavyMetalExceedsThreshold :
    LegalModel (HeavyMetalClass → Nat → Nat → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
        "2026-03-30", 1, "1"⟩,
        "实施刑法第三百三十八条规定的行为，具有下列情形之一的，应当认定为“严重污染环境”：\n（一）在饮用水水源保护区、自然保护地核心保护区等依法确定的重点保护区域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质的；\n（二）非法排放、倾倒、处置危险废物三吨以上的；\n（三）排放、倾倒、处置含铅、汞、镉、铬、砷、铊、锑的污染物，超过国家或者地方污染物排放标准三倍以上的；\n（四）排放、倾倒、处置含镍、铜、锌、银、钒、锰、钴的污染物，超过国家或者地方污染物排放标准十倍以上的；\n（五）通过暗管、渗井、渗坑、裂隙、溶洞、灌注、非紧急情况下开启大气应急排放通道等逃避监管的方式排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质的；\n（六）二年内曾因在重污染天气预警期间，违反国家规定，超标排放二氧化硫、氮氧化物等实行排放总量控制的大气污染物受过二次以上行政处罚，又实施此类行为的；\n（七）实行排污许可重点管理的单位的人员，篡改、伪造自动监测数据或者干扰自动监测设施，排放化学需氧量、氨氮、总磷、总氮、二氧化硫、氮氧化物、颗粒物、挥发性有机物等国家规定自动监测的污染物的；\n（八）二年内曾因违反国家规定，排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质受过二次以上行政处罚，又实施此类行为的；\n（九）违法所得或者致使公私财产损失三十万元以上的；\n（十）致使乡镇集中式饮用水水源取水中断十二小时以上的；\n（十一）其他严重污染环境的情形。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 17, "1"⟩,
          "下列物质应当认定为刑法第三百三十八条规定的“有毒物质”：\n（一）危险废物，是指列入国家危险废物名录，或者根据国家规定的危险废物鉴别标准和鉴别方法认定的，具有危险特性的固体废物；\n（二）《关于持久性有机污染物的斯德哥尔摩公约》附件所列物质；\n（三）重金属含量超过国家或者地方污染物排放标准的污染物；\n（四）其他具有毒性，可能污染环境的物质。"⟩,
        .relatedProvision, "第17条第3项确认重金属含量超过国家或地方污染物排放标准的污染物属刑法第338条“有毒物质”。"⟩]
     methods := [.literal, .systematic]
     conclusion := "在标准限值大于零前提下，第一类七种重金属超标3倍以上当且仅当实测浓度不低于标准限值4倍；第二类七种重金属超标10倍以上当且仅当实测浓度不低于标准限值11倍。"
     scopeNote := "标准限值为0表示未配置有效排放标准，直接返回 false 防止除零与真空入罪。" },
   fun cls limit actual =>
     decide (0 < limit) &&
     match cls with
     | .classILeadMercuryCadmiumChromiumArsenicThalliumAntimony =>
       decide (4 * limit ≤ actual)
     | .classIINickelCopperZincSilverVanadiumManganeseCobalt =>
       decide (11 * limit ≤ actual)⟩

/-- 《法释〔2023〕7号》第19条第1至3款违法所得合计（分）、公私财产损失合计（分）及“二年内”（公历 `addYearsClamped? 2` 对年对日）时间窗口核定。 -/
@[legal_model] def computePollutionEconomicMetrics :
    LegalModel (PollutionEconomicAndWindowFacts → Nat × Nat × Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
        "2026-03-30", 19, "3"⟩,
        "本解释所称“公私财产损失”，包括实施刑法第三百三十八条、第三百三十九条规定的行为直接造成财产损毁、减少的实际价值，为防止污染扩大、消除污染而采取必要合理措施所产生的费用，以及处置突发环境事件的应急监测费用。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 19, "1"⟩,
          "本解释所称“二年内”，以第一次违法行为受到行政处罚的生效之日与又实施相应行为之日的时间间隔计算确定。"⟩,
        .relatedProvision, "第19条第1款：“二年内”以第一次违法行为受到行政处罚的生效之日与又实施相应行为之日的时间间隔计算确定。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 19, "2"⟩,
          "本解释所称“违法所得”，是指实施刑法第二百二十九条、第三百三十八条、第三百三十九条规定的行为所得和可得的全部违法收入。"⟩,
        .relatedProvision, "第19条第2款：“违法所得”包括实施规定行为所得和可得的全部违法收入。"⟩]
     methods := [.literal]
     conclusion := "违法所得为已得与可得违法收入之和，公私财产损失为直接财产损毁减少价值、防止污染扩大与消除污染必要合理费用及应急监测费用三项之和，二年内窗口按首次行政处罚生效日起算的精确公历二年期间（兼容闰年跨度与二月末截断）核定。"
     scopeNote := "全部金额以整数“分”（1元 = 100分）无损累加，时间窗口由 CnLaw.Kernel.TimePeriod 公历引擎计算。" },
   fun e =>
     (e.illegalRevenueReceivedFen + e.illegalRevenueReceivableFen,
      e.directPropertyDamageFen + e.pollutionPreventionEliminationCostFen + e.emergencyMonitoringFeeFen,
      match e.adminPenaltyWindowDates.1.addYearsClamped? 2 with
      | none => false
      | some exp =>
        e.adminPenaltyWindowDates.2.valid &&
        e.adminPenaltyWindowDates.1.le e.adminPenaltyWindowDates.2 &&
        e.adminPenaltyWindowDates.2.le exp)⟩

/-- 《法释〔2023〕7号》第1条第1至11项“严重污染环境”（第338条第一档 `0..36` 个月）构成要件核验。 -/
@[legal_model] def qualifiesArt338Tier1SeriousPollution :
    LegalModel (Art338PollutionFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
        "2026-03-30", 1, "1"⟩,
        "实施刑法第三百三十八条规定的行为，具有下列情形之一的，应当认定为“严重污染环境”：\n（一）在饮用水水源保护区、自然保护地核心保护区等依法确定的重点保护区域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质的；\n（二）非法排放、倾倒、处置危险废物三吨以上的；\n（三）排放、倾倒、处置含铅、汞、镉、铬、砷、铊、锑的污染物，超过国家或者地方污染物排放标准三倍以上的；\n（四）排放、倾倒、处置含镍、铜、锌、银、钒、锰、钴的污染物，超过国家或者地方污染物排放标准十倍以上的；\n（五）通过暗管、渗井、渗坑、裂隙、溶洞、灌注、非紧急情况下开启大气应急排放通道等逃避监管的方式排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质的；\n（六）二年内曾因在重污染天气预警期间，违反国家规定，超标排放二氧化硫、氮氧化物等实行排放总量控制的大气污染物受过二次以上行政处罚，又实施此类行为的；\n（七）实行排污许可重点管理的单位的人员，篡改、伪造自动监测数据或者干扰自动监测设施，排放化学需氧量、氨氮、总磷、总氮、二氧化硫、氮氧化物、颗粒物、挥发性有机物等国家规定自动监测的污染物的；\n（八）二年内曾因违反国家规定，排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质受过二次以上行政处罚，又实施此类行为的；\n（九）违法所得或者致使公私财产损失三十万元以上的；\n（十）致使乡镇集中式饮用水水源取水中断十二小时以上的；\n（十一）其他严重污染环境的情形。"⟩
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 338 "1"
        "违反国家规定，排放、倾倒或者处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质，严重污染环境的，处三年以下有期徒刑或者拘役，并处或者单处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金；有下列情形之一的，处七年以上有期徒刑，并处罚金：",
        .relatedProvision, "刑法第338条第1款基本档：严重污染环境的，处三年以下有期徒刑或者拘役，并处或者单处罚金。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 19, "1"⟩,
          "本解释所称“二年内”，以第一次违法行为受到行政处罚的生效之日与又实施相应行为之日的时间间隔计算确定。"⟩,
        .relatedProvision, "二年内行政处罚间隔自首次行政处罚生效日起算。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 19, "3"⟩,
          "本解释所称“公私财产损失”，包括实施刑法第三百三十八条、第三百三十九条规定的行为直接造成财产损毁、减少的实际价值，为防止污染扩大、消除污染而采取必要合理措施所产生的费用，以及处置突发环境事件的应急监测费用。"⟩,
        .relatedProvision, "公私财产损失含直接损失、防污清污必要合理费用及应急监测费用。"⟩]
     methods := [.literal, .systematic]
     conclusion := "违反国家规定并符合《法释〔2023〕7号》（2026-03-30 修正重公布版）第1条十一项情形之一（重点保护区排毒、非法处置危废≥3吨、一类重金属超标≥3倍、二类重金属超标≥10倍、暗管渗井等逃避监管排毒、重污染预警二年二次受罚又超标、实行排污许可重点管理的单位人员篡改干扰自动监测排污、二年二次排毒受罚又实施、违法所得或损失≥30万元、乡镇水源中断≥12小时或其他严重污染）的，成立“严重污染环境”。"
     scopeNote := "同时达到第2条或第3条更高档位标准的，由量刑路由函数优先匹配高档位。" },
   fun f =>
     let metrics := computePollutionEconomicMetrics.expected f.economics
     let totalGainFen := metrics.1
     let totalLossFen := metrics.2.1
     let withinTwoYears := metrics.2.2
     let item1 := f.inKeyProtectedZone.and f.dischargesRadioactiveInfectiousOrToxic
     let item2 := FactStatus.ofBool (decide (3_000 ≤ f.illegalHazardousWasteKg))
     let item3 := FactStatus.ofBool
       (heavyMetalExceedsThreshold.expected
         .classILeadMercuryCadmiumChromiumArsenicThalliumAntimony
         f.classIHeavyMetalLimit f.classIHeavyMetalActual)
     let item4 := FactStatus.ofBool
       (heavyMetalExceedsThreshold.expected
         .classIINickelCopperZincSilverVanadiumManganeseCobalt
         f.classIIHeavyMetalLimit f.classIIHeavyMetalActual)
     let item5 := f.hasRegulatoryEvasionMethod.and f.dischargesRadioactiveInfectiousOrToxic
     let item6 := f.inHeavyPollutionWeatherAlert.and
       (f.exceedsTotalControlledAirPollutant.and
         (FactStatus.ofBool (decide (2 ≤ f.priorWeatherAlertAdminPenalties) && withinTwoYears)))
     let item7 := f.isKeyDischargePermitUnitStaff.and
       (f.tampersOrInterferesAutoMonitoring.and f.dischargesAutoMonitoredPollutant)
     let item8 := f.dischargesRadioactiveInfectiousOrToxic.and
       (FactStatus.ofBool (decide (2 ≤ f.priorToxicDischargeAdminPenalties) && withinTwoYears))
     let item9 := FactStatus.ofBool (decide (30_000_000 ≤ totalGainFen ∨ 30_000_000 ≤ totalLossFen))
     let item10 := FactStatus.ofBool
       (decide (f.waterInterruptionLevel == some .townshipCentralized ∧ 12 ≤ f.waterInterruptionHours))
     let anyItem :=
       item1.or (item2.or (item3.or (item4.or (item5.or
         (item6.or (item7.or (item8.or (item9.or (item10.or f.otherSeriousPollution)))))))))
     f.violatesStateRegulations.and anyItem⟩

/-- 《法释〔2023〕7号》第2条第1至11项“情节严重”（第338条第二档 `36..84` 个月并处罚金）构成要件核验。 -/
@[legal_model] def qualifiesArt338Tier2SeriousCircumstances :
    LegalModel (Art338PollutionFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
        "2026-03-30", 2, "1"⟩,
        "实施刑法第三百三十八条规定的行为，具有下列情形之一的，应当认定为“情节严重”：\n（一）在饮用水水源保护区、自然保护地核心保护区等依法确定的重点保护区域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质，造成相关区域的生态功能退化或者野生生物资源严重破坏的；\n（二）向国家确定的重要江河、湖泊水域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质，造成相关水域的生态功能退化或者水生生物资源严重破坏的；\n（三）非法排放、倾倒、处置危险废物一百吨以上的；\n（四）违法所得或者致使公私财产损失一百万元以上的；\n（五）致使县级城区集中式饮用水水源取水中断十二小时以上的；\n（六）致使永久基本农田、公益林地十亩以上，其他农用地二十亩以上，其他土地五十亩以上基本功能丧失或者遭受永久性破坏的；\n（七）致使森林或者其他林木死亡五十立方米以上，或者幼树死亡二千五百株以上的；\n（八）致使疏散、转移群众五千人以上的；\n（九）致使三十人以上中毒的；\n（十）致使一人以上重伤、严重疾病或者三人以上轻伤的；\n（十一）其他情节严重的情形。"⟩
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 338 "1"
        "违反国家规定，排放、倾倒或者处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质，严重污染环境的，处三年以下有期徒刑或者拘役，并处或者单处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金；有下列情形之一的，处七年以上有期徒刑，并处罚金：",
        .relatedProvision, "刑法第338条第1款第二档：情节严重的，处三年以上七年以下有期徒刑，并处罚金。"⟩]
     methods := [.literal, .systematic]
     conclusion := "违反国家规定并符合《法释〔2023〕7号》第2条十一项情形之一（重点区域生态退化、重要江河湖泊生态退化、危废≥100吨、违法所得或损失≥100万元、县级城区水源中断≥12小时、永久基本农田或公益林≥10亩/其他农用地≥20亩/其他土地≥50亩毁坏、林木死亡≥50立方米或幼树≥2500株、疏散转移≥5000人、中毒≥30人、重伤或严重疾病≥1人或轻伤≥3人、其他情节严重）的，成立第338条“情节严重”。"
     scopeNote := "同时满足第3条七年以上有期徒刑要件时，由量刑路由函数优先升入第三档。" },
   fun f =>
     let metrics := computePollutionEconomicMetrics.expected f.economics
     let totalGainFen := metrics.1
     let totalLossFen := metrics.2.1
     let item1 := f.inKeyProtectedZone.and
       (f.dischargesRadioactiveInfectiousOrToxic.and f.keyZoneEcoDegradationOrSevereWildlifeDamage)
     let item2 := f.inStateMajorRiverOrLake.and
       (f.dischargesRadioactiveInfectiousOrToxic.and f.majorWaterEcoDegradationOrSevereAquaticDamage)
     let item3 := FactStatus.ofBool (decide (100_000 ≤ f.illegalHazardousWasteKg))
     let item4 := FactStatus.ofBool (decide (100_000_000 ≤ totalGainFen ∨ 100_000_000 ≤ totalLossFen))
     let item5 := FactStatus.ofBool
       (decide (f.waterInterruptionLevel == some .countyUrbanCentralized ∧ 12 ≤ f.waterInterruptionHours))
     let item6 := FactStatus.ofBool
       (decide (10 ≤ f.permanentBasicFarmlandDestroyedMu ∨
                10 ≤ f.publicWelfareForestDestroyedMu ∨
                20 ≤ f.otherAgriLandDestroyedMu ∨
                50 ≤ f.otherLandDestroyedMu))
     let item7 := FactStatus.ofBool
       (decide (50 ≤ f.forestTreesDeadCubicMeters ∨ 2_500 ≤ f.saplingsDeadCount))
     let item8 := FactStatus.ofBool (decide (5_000 ≤ f.evacuatedRelocatedPeople))
     let item9 := FactStatus.ofBool (decide (30 ≤ f.poisonedPeople))
     let item10 := FactStatus.ofBool
       (decide (1 ≤ f.seriousInjuriesOrIllnesses ∨ 3 ≤ f.minorInjuries))
     let anyItem :=
       item1.or (item2.or (item3.or (item4.or (item5.or
         (item6.or (item7.or (item8.or (item9.or (item10.or f.otherSeriousCircumstances)))))))))
     f.violatesStateRegulations.and anyItem⟩

/-- 《刑法修正案（十一）》第338条第1款第1至4项联读《法释〔2023〕7号》第3条（第三档 `84..180` 个月并处罚金）构成要件核验。 -/
@[legal_model] def qualifiesArt338Tier3SevenYearsOrMore :
    LegalModel (Art338PollutionFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
        "2026-03-30", 3, "1"⟩,
        "实施刑法第三百三十八条规定的行为，具有下列情形之一的，应当处七年以上有期徒刑，并处罚金：\n（一）在饮用水水源保护区、自然保护地核心保护区等依法确定的重点保护区域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质，具有下列情形之一的：\n1.致使设区的市级城区集中式饮用水水源取水中断十二小时以上的；\n2.造成自然保护地主要保护的生态系统严重退化，或者主要保护的自然景观损毁的；\n3.造成国家重点保护的野生动植物资源或者国家重点保护物种栖息地、生长环境严重破坏的；\n4.其他情节特别严重的情形。\n（二）向国家确定的重要江河、湖泊水域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质，具有下列情形之一的：\n1.造成国家确定的重要江河、湖泊水域生态系统严重退化的；\n2.造成国家重点保护的野生动植物资源严重破坏的；\n3.其他情节特别严重的情形。\n（三）致使永久基本农田五十亩以上基本功能丧失或者遭受永久性破坏的；\n（四）致使三人以上重伤、严重疾病，或者一人以上严重残疾、死亡的。"⟩
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 338 "1"
        "违反国家规定，排放、倾倒或者处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质，严重污染环境的，处三年以下有期徒刑或者拘役，并处或者单处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金；有下列情形之一的，处七年以上有期徒刑，并处罚金：",
        .relatedProvision, "第338条第1款第三档：有下列情形之一的，处七年以上有期徒刑，并处罚金。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 338 "1.1"
        "（一）在饮用水水源保护区、自然保护地核心保护区等依法确定的重点保护区域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质，情节特别严重的；",
        .relatedProvision, "第338条第1款第1项：重点保护区域排毒情节特别严重。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 338 "1.2"
        "（二）向国家确定的重要江河、湖泊水域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质，情节特别严重的；",
        .relatedProvision, "第338条第1款第2项：国家重要江河湖泊水域排毒情节特别严重。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 338 "1.3"
        "（三）致使大量永久基本农田基本功能丧失或者遭受永久性破坏的；",
        .relatedProvision, "第338条第1款第3项：致使大量永久基本农田基本功能丧失或遭受永久性破坏。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 338 "1.4"
        "（四）致使多人重伤、严重疾病，或者致人严重残疾、死亡的。",
        .relatedProvision, "第338条第1款第4项：致使多人重伤、严重疾病，或者致人严重残疾、死亡。"⟩]
     methods := [.literal, .systematic]
     conclusion := "《法释〔2023〕7号》第3条首次细化第338条七年以上重刑档：（一）重点保护区排毒致设区的市级城区水源中断≥12小时、主要生态系统严重退化/景观损毁、国家重点保护物种或栖息地严重破坏等；（二）重要江河湖泊排毒致水域生态系统严重退化或国家重点保护物种严重破坏等；（三）永久基本农田损毁≥50亩；（四）重伤/严重疾病≥3人或严重残疾/死亡≥1人。"
     scopeNote := "第3项严格限定永久基本农田50亩以上，公益林地50亩以上若不触发其他项仍留存于第2条第二档。" },
   fun f =>
     let cityWater12h := FactStatus.ofBool
       (decide (f.waterInterruptionLevel == some .prefecturalCityUrbanCentralized ∧
                12 ≤ f.waterInterruptionHours))
     let prong1Sub :=
       cityWater12h.or
         (f.keyZoneMainEcosystemSevereDegradationOrLandscapeDestroyed.or
           (f.keyZoneStateProtectedSpeciesOrHabitatSeverelyDestroyed.or
             f.keyZoneOtherEspeciallySerious))
     let prong1 := f.inKeyProtectedZone.and
       (f.dischargesRadioactiveInfectiousOrToxic.and prong1Sub)
     let prong2Sub :=
       f.majorWaterEcosystemSevereDegradation.or
         (f.majorWaterStateProtectedSpeciesSeverelyDestroyed.or
           f.majorWaterOtherEspeciallySerious)
     let prong2 := f.inStateMajorRiverOrLake.and
       (f.dischargesRadioactiveInfectiousOrToxic.and prong2Sub)
     let prong3 := FactStatus.ofBool (decide (50 ≤ f.permanentBasicFarmlandDestroyedMu))
     let prong4 := FactStatus.ofBool
       (decide (3 ≤ f.seriousInjuriesOrIllnesses ∨ 1 ≤ f.severeDisabilitiesOrDeaths))
     f.violatesStateRegulations.and (prong1.or (prong2.or (prong3.or prong4)))⟩

/-- 《法释〔2023〕7号》第5条五项法定从重处罚触发判定。 -/
@[legal_model] def hasFashi2023Art5Aggravation :
    LegalModel (PollutionAggravationFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
        "2026-03-30", 5, "1"⟩,
        "实施刑法第三百三十八条、第三百三十九条规定的犯罪行为，具有下列情形之一的，应当从重处罚：\n（一）阻挠环境监督检查或者突发环境事件调查，尚不构成妨害公务等犯罪的；\n（二）在医院、学校、居民区等人口集中地区及其附近，违反国家规定排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质的；\n（三）在突发环境事件处置期间或者被责令限期整改期间，违反国家规定排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质的；\n（四）具有危险废物经营许可证的企业违反国家规定排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质的；\n（五）实行排污许可重点管理的企业事业单位和其他生产经营者未依法取得排污许可证，排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质的。"⟩
     methods := [.literal]
     conclusion := "具备《法释〔2023〕7号》第5条五项情形中任一确证事实时，应当在对应法定刑幅度内从重处罚。"
     scopeNote := "第1项以尚不构成妨害公务等犯罪为前提。" },
   fun a =>
     a.obstructingInspectionBelowArt277.or
       (a.inOrNearDenselyPopulatedArea.or
         (a.duringEmergencyOrOrderedRectification.or
           (a.licensedHazardousWasteEnterpriseViolating.or
             a.keyPermitEntityLackingDischargePermit)))⟩

/-- 《法释〔2023〕7号》第4条对刑法第339条第1款非法处置进口的固体废物罪“致使公私财产遭受重大损失或者严重危害人体健康”的跨条文援引核定。 -/
@[legal_model] def qualifiesFashi2023Art4ImportedWasteMajorHarm :
    LegalModel (Art338PollutionFacts → FactStatus → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
        "2026-03-30", 4, "1"⟩,
        "实施刑法第三百三十九条第一款规定的行为，具有下列情形之一的，应当认定为“致使公私财产遭受重大损失或者严重危害人体健康”：\n（一）致使公私财产损失一百万元以上的；\n（二）具有本解释第二条第五项至第十项规定情形之一的；\n（三）其他致使公私财产遭受重大损失或者严重危害人体健康的情形。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 2, "1"⟩,
          "实施刑法第三百三十八条规定的行为，具有下列情形之一的，应当认定为“情节严重”：\n（一）在饮用水水源保护区、自然保护地核心保护区等依法确定的重点保护区域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质，造成相关区域的生态功能退化或者野生生物资源严重破坏的；\n（二）向国家确定的重要江河、湖泊水域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质，造成相关水域的生态功能退化或者水生生物资源严重破坏的；\n（三）非法排放、倾倒、处置危险废物一百吨以上的；\n（四）违法所得或者致使公私财产损失一百万元以上的；\n（五）致使县级城区集中式饮用水水源取水中断十二小时以上的；\n（六）致使永久基本农田、公益林地十亩以上，其他农用地二十亩以上，其他土地五十亩以上基本功能丧失或者遭受永久性破坏的；\n（七）致使森林或者其他林木死亡五十立方米以上，或者幼树死亡二千五百株以上的；\n（八）致使疏散、转移群众五千人以上的；\n（九）致使三十人以上中毒的；\n（十）致使一人以上重伤、严重疾病或者三人以上轻伤的；\n（十一）其他情节严重的情形。"⟩,
        .relatedProvision, "第4条第2项直接准用本解释第2条第5项至第10项规定情形。"⟩]
     methods := [.literal, .systematic]
     conclusion := "《法释〔2023〕7号》第4条以公私财产损失100万元以上（不含纯违法所得）、第2条第5至10项实害情形或其他重大损失/健康危害认定第339条第1款入罪实害。"
     scopeNote := "注意第4条第1项仅计“致使公私财产损失一百万元以上”，区别于第2条第4项同时计入违法所得。" },
   fun f otherMajorHarm =>
     let totalLossFen := (computePollutionEconomicMetrics.expected f.economics).2.1
     let loss100w := FactStatus.ofBool (decide (100_000_000 ≤ totalLossFen))
     let art2Items5To10 := FactStatus.ofBool
       (decide ((f.waterInterruptionLevel == some .countyUrbanCentralized ∧ 12 ≤ f.waterInterruptionHours) ∨
                10 ≤ f.permanentBasicFarmlandDestroyedMu ∨
                10 ≤ f.publicWelfareForestDestroyedMu ∨
                20 ≤ f.otherAgriLandDestroyedMu ∨
                50 ≤ f.otherLandDestroyedMu ∨
                50 ≤ f.forestTreesDeadCubicMeters ∨
                2_500 ≤ f.saplingsDeadCount ∨
                5_000 ≤ f.evacuatedRelocatedPeople ∨
                30 ≤ f.poisonedPeople ∨
                1 ≤ f.seriousInjuriesOrIllnesses ∨
                3 ≤ f.minorInjuries))
     loss100w.or (art2Items5To10.or otherMajorHarm)⟩

/-- 第338条污染环境罪三档量刑及从重处罚路由：按第三档（`84..180`月+必并罚金）> 第二档（`36..84`月+必并罚金）> 第一档（`0..36`月+并处或单处罚金）择高适用。 -/
@[legal_model] def routeArt338PollutionSentence :
    LegalModel (Art338PollutionFacts → Option EnvSentenceBand) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 338 "1"
        "违反国家规定，排放、倾倒或者处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质，严重污染环境的，处三年以下有期徒刑或者拘役，并处或者单处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金；有下列情形之一的，处七年以上有期徒刑，并处罚金："
     supporting := [
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 1, "1"⟩,
          "实施刑法第三百三十八条规定的行为，具有下列情形之一的，应当认定为“严重污染环境”：\n（一）在饮用水水源保护区、自然保护地核心保护区等依法确定的重点保护区域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质的；\n（二）非法排放、倾倒、处置危险废物三吨以上的；\n（三）排放、倾倒、处置含铅、汞、镉、铬、砷、铊、锑的污染物，超过国家或者地方污染物排放标准三倍以上的；\n（四）排放、倾倒、处置含镍、铜、锌、银、钒、锰、钴的污染物，超过国家或者地方污染物排放标准十倍以上的；\n（五）通过暗管、渗井、渗坑、裂隙、溶洞、灌注、非紧急情况下开启大气应急排放通道等逃避监管的方式排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质的；\n（六）二年内曾因在重污染天气预警期间，违反国家规定，超标排放二氧化硫、氮氧化物等实行排放总量控制的大气污染物受过二次以上行政处罚，又实施此类行为的；\n（七）实行排污许可重点管理的单位的人员，篡改、伪造自动监测数据或者干扰自动监测设施，排放化学需氧量、氨氮、总磷、总氮、二氧化硫、氮氧化物、颗粒物、挥发性有机物等国家规定自动监测的污染物的；\n（八）二年内曾因违反国家规定，排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质受过二次以上行政处罚，又实施此类行为的；\n（九）违法所得或者致使公私财产损失三十万元以上的；\n（十）致使乡镇集中式饮用水水源取水中断十二小时以上的；\n（十一）其他严重污染环境的情形。"⟩,
        .authoritativeInterpretation, "第一档“严重污染环境”具体标准。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 2, "1"⟩,
          "实施刑法第三百三十八条规定的行为，具有下列情形之一的，应当认定为“情节严重”：\n（一）在饮用水水源保护区、自然保护地核心保护区等依法确定的重点保护区域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质，造成相关区域的生态功能退化或者野生生物资源严重破坏的；\n（二）向国家确定的重要江河、湖泊水域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质，造成相关水域的生态功能退化或者水生生物资源严重破坏的；\n（三）非法排放、倾倒、处置危险废物一百吨以上的；\n（四）违法所得或者致使公私财产损失一百万元以上的；\n（五）致使县级城区集中式饮用水水源取水中断十二小时以上的；\n（六）致使永久基本农田、公益林地十亩以上，其他农用地二十亩以上，其他土地五十亩以上基本功能丧失或者遭受永久性破坏的；\n（七）致使森林或者其他林木死亡五十立方米以上，或者幼树死亡二千五百株以上的；\n（八）致使疏散、转移群众五千人以上的；\n（九）致使三十人以上中毒的；\n（十）致使一人以上重伤、严重疾病或者三人以上轻伤的；\n（十一）其他情节严重的情形。"⟩,
        .authoritativeInterpretation, "第二档“情节严重”具体标准。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 3, "1"⟩,
          "实施刑法第三百三十八条规定的行为，具有下列情形之一的，应当处七年以上有期徒刑，并处罚金：\n（一）在饮用水水源保护区、自然保护地核心保护区等依法确定的重点保护区域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质，具有下列情形之一的：\n1.致使设区的市级城区集中式饮用水水源取水中断十二小时以上的；\n2.造成自然保护地主要保护的生态系统严重退化，或者主要保护的自然景观损毁的；\n3.造成国家重点保护的野生动植物资源或者国家重点保护物种栖息地、生长环境严重破坏的；\n4.其他情节特别严重的情形。\n（二）向国家确定的重要江河、湖泊水域排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质，具有下列情形之一的：\n1.造成国家确定的重要江河、湖泊水域生态系统严重退化的；\n2.造成国家重点保护的野生动植物资源严重破坏的；\n3.其他情节特别严重的情形。\n（三）致使永久基本农田五十亩以上基本功能丧失或者遭受永久性破坏的；\n（四）致使三人以上重伤、严重疾病，或者一人以上严重残疾、死亡的。"⟩,
        .authoritativeInterpretation, "第三档“处七年以上有期徒刑，并处罚金”具体标准。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 5, "1"⟩,
          "实施刑法第三百三十八条、第三百三十九条规定的犯罪行为，具有下列情形之一的，应当从重处罚：\n（一）阻挠环境监督检查或者突发环境事件调查，尚不构成妨害公务等犯罪的；\n（二）在医院、学校、居民区等人口集中地区及其附近，违反国家规定排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质的；\n（三）在突发环境事件处置期间或者被责令限期整改期间，违反国家规定排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质的；\n（四）具有危险废物经营许可证的企业违反国家规定排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质的；\n（五）实行排污许可重点管理的企业事业单位和其他生产经营者未依法取得排污许可证，排放、倾倒、处置有放射性的废物、含传染病病原体的废物、有毒物质或者其他有害物质的。"⟩,
        .authoritativeInterpretation, "五项法定从重处罚情形。"⟩]
     methods := [.literal, .systematic]
     conclusion := "污染环境行为经三档构成要件核验后，严格按最高确证档位匹配自由刑与罚金模式，并附随《法释〔2023〕7号》第5条从重标志。"
     scopeNote := "同时构成其他更重犯罪时的竞合择一重由第三节专门函数核定。" },
   fun f =>
     let heavier := hasFashi2023Art5Aggravation.expected f.aggravation == .established
     if qualifiesArt338Tier3SevenYearsOrMore.expected f == .established then
       some ⟨.environmentalPollution338, .sevenYearsOrMoreFixedTerm, .mandatoryConcurrentFine, heavier⟩
     else if qualifiesArt338Tier2SeriousCircumstances.expected f == .established then
       some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, heavier⟩
     else if qualifiesArt338Tier1SeriousPollution.expected f == .established then
       some ⟨.environmentalPollution338, .upToThreeYearsOrDetention, .concurrentOrStandaloneFine, heavier⟩
     else
       none⟩

/-- 定理 3：第一类/第二类重金属超标倍数无浮点交叉相乘等价性（`4 * limit ≤ actual ↔ actual - limit ≥ 3 * limit` 及 `11 * limit ≤ actual ↔ actual - limit ≥ 10 * limit`）与 4 倍浓度下两类重金属定罪分水岭。 -/
theorem heavyMetalExceedsThreshold_crossMultiply_iff_and_classI_vs_classII_boundary :
    (∀ (limit actual : Nat),
      heavyMetalExceedsThreshold.expected
        .classILeadMercuryCadmiumChromiumArsenicThalliumAntimony limit actual = true ↔
        0 < limit ∧ 4 * limit ≤ actual) ∧
    (∀ (limit actual : Nat),
      heavyMetalExceedsThreshold.expected
        .classIINickelCopperZincSilverVanadiumManganeseCobalt limit actual = true ↔
        0 < limit ∧ 11 * limit ≤ actual) ∧
    (∀ (limit actual : Nat), 0 < limit →
      (4 * limit ≤ actual ↔ limit ≤ actual ∧ 3 * limit ≤ actual - limit) ∧
      (11 * limit ≤ actual ↔ limit ≤ actual ∧ 10 * limit ≤ actual - limit)) ∧
    heavyMetalExceedsThreshold.expected
      .classILeadMercuryCadmiumChromiumArsenicThalliumAntimony 0 0 = false ∧
    heavyMetalExceedsThreshold.expected
      .classILeadMercuryCadmiumChromiumArsenicThalliumAntimony 10 39 = false ∧
    heavyMetalExceedsThreshold.expected
      .classILeadMercuryCadmiumChromiumArsenicThalliumAntimony 10 40 = true ∧
    heavyMetalExceedsThreshold.expected
      .classIINickelCopperZincSilverVanadiumManganeseCobalt 10 40 = false ∧
    heavyMetalExceedsThreshold.expected
      .classIINickelCopperZincSilverVanadiumManganeseCobalt 10 109 = false ∧
    heavyMetalExceedsThreshold.expected
      .classIINickelCopperZincSilverVanadiumManganeseCobalt 10 110 = true := by
  refine ⟨?_, ?_, ?_, by decide, by decide, by decide, by decide, by decide, by decide⟩
  · intro limit actual
    simp [heavyMetalExceedsThreshold]
  · intro limit actual
    simp [heavyMetalExceedsThreshold]
  · intro limit actual hPos
    constructor <;> omega

/-- 定理 4：《法释〔2023〕7号》（经《法释〔2026〕4号》修正并删除原第19条第2款后，2026-03-30 施行重公布版）第19条第1至3款违法所得（已得+可得）、公私财产损失（直接损失+防污清污费+应急监测费）精确分值聚合与公历二年内（跨闰年 `2023-08-16 → 2025-08-16` 含本数及次日届满）时间窗口充要刻画。 -/
theorem fashi2023Art19_totalLossAndTwoYearWindow_iff :
    (∀ e : PollutionEconomicAndWindowFacts,
      computePollutionEconomicMetrics.expected e =
        (e.illegalRevenueReceivedFen + e.illegalRevenueReceivableFen,
         e.directPropertyDamageFen + e.pollutionPreventionEliminationCostFen + e.emergencyMonitoringFeeFen,
         match e.adminPenaltyWindowDates.1.addYearsClamped? 2 with
         | none => false
         | some exp =>
           e.adminPenaltyWindowDates.2.valid &&
           e.adminPenaltyWindowDates.1.le e.adminPenaltyWindowDates.2 &&
           e.adminPenaltyWindowDates.2.le exp)) ∧
    (computePollutionEconomicMetrics.expected
      ⟨15_000_000, 15_000_000, 10_000_000, 18_000_000, 2_000_000, (⟨2023, 8, 16⟩, ⟨2025, 8, 16⟩)⟩) =
      (30_000_000, 30_000_000, true) ∧
    (computePollutionEconomicMetrics.expected
      ⟨15_000_000, 14_999_999, 10_000_000, 18_000_000, 1_999_999, (⟨2023, 8, 16⟩, ⟨2025, 8, 17⟩)⟩) =
      (29_999_999, 29_999_999, false) := by
  refine ⟨fun _ => rfl, by decide, by decide⟩

/-- 定理 5：第338条三档量刑阶梯全称充要刻画，以及危险废物（3吨=`3_000`kg vs 100吨=`100_000`kg）、违法所得/财产损失（30万元=`30_000_000`分 vs 100万元=`100_000_000`分）、二年二次行政处罚、疏散5000人、中毒30人与林木幼树死亡 ±1 临界点验证。 -/
theorem art338_threeTier_routing_iff_and_hazardousWaste_loss_boundaries :
    (∀ f : Art338PollutionFacts,
      (routeArt338PollutionSentence.expected f =
        some ⟨.environmentalPollution338, .sevenYearsOrMoreFixedTerm, .mandatoryConcurrentFine,
              hasFashi2023Art5Aggravation.expected f.aggravation == .established⟩ ↔
        qualifiesArt338Tier3SevenYearsOrMore.expected f = .established) ∧
      (routeArt338PollutionSentence.expected f =
        some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine,
              hasFashi2023Art5Aggravation.expected f.aggravation == .established⟩ ↔
        qualifiesArt338Tier3SevenYearsOrMore.expected f ≠ .established ∧
        qualifiesArt338Tier2SeriousCircumstances.expected f = .established) ∧
      (routeArt338PollutionSentence.expected f =
        some ⟨.environmentalPollution338, .upToThreeYearsOrDetention, .concurrentOrStandaloneFine,
              hasFashi2023Art5Aggravation.expected f.aggravation == .established⟩ ↔
        qualifiesArt338Tier3SevenYearsOrMore.expected f ≠ .established ∧
        qualifiesArt338Tier2SeriousCircumstances.expected f ≠ .established ∧
        qualifiesArt338Tier1SeriousPollution.expected f = .established) ∧
      (routeArt338PollutionSentence.expected f = none ↔
        qualifiesArt338Tier3SevenYearsOrMore.expected f ≠ .established ∧
        qualifiesArt338Tier2SeriousCircumstances.expected f ≠ .established ∧
        qualifiesArt338Tier1SeriousPollution.expected f ≠ .established)) ∧
    (
     let zeroEcon : PollutionEconomicAndWindowFacts := ⟨0, 0, 0, 0, 0, (⟨2024, 1, 1⟩, ⟨2024, 1, 1⟩)⟩
     let zeroAgg : PollutionAggravationFacts := ⟨.negated, .negated, .negated, .negated, .negated⟩
     let base : Art338PollutionFacts :=
       { violatesStateRegulations := .established, dischargesRadioactiveInfectiousOrToxic := .negated,
         inKeyProtectedZone := .negated, inStateMajorRiverOrLake := .negated, illegalHazardousWasteKg := 0,
         classIHeavyMetalLimit := 0, classIHeavyMetalActual := 0, classIIHeavyMetalLimit := 0, classIIHeavyMetalActual := 0,
         hasRegulatoryEvasionMethod := .negated, inHeavyPollutionWeatherAlert := .negated,
         exceedsTotalControlledAirPollutant := .negated, priorWeatherAlertAdminPenalties := 0,
         isKeyDischargePermitUnitStaff := .negated, tampersOrInterferesAutoMonitoring := .negated,
         dischargesAutoMonitoredPollutant := .negated, priorToxicDischargeAdminPenalties := 0,
         economics := zeroEcon, waterInterruptionLevel := none, waterInterruptionHours := 0,
         keyZoneEcoDegradationOrSevereWildlifeDamage := .negated, majorWaterEcoDegradationOrSevereAquaticDamage := .negated,
         keyZoneMainEcosystemSevereDegradationOrLandscapeDestroyed := .negated,
         keyZoneStateProtectedSpeciesOrHabitatSeverelyDestroyed := .negated, keyZoneOtherEspeciallySerious := .negated,
         majorWaterEcosystemSevereDegradation := .negated, majorWaterStateProtectedSpeciesSeverelyDestroyed := .negated,
         majorWaterOtherEspeciallySerious := .negated, permanentBasicFarmlandDestroyedMu := 0,
         publicWelfareForestDestroyedMu := 0, otherAgriLandDestroyedMu := 0, otherLandDestroyedMu := 0,
         forestTreesDeadCubicMeters := 0, saplingsDeadCount := 0, evacuatedRelocatedPeople := 0,
         poisonedPeople := 0, minorInjuries := 0, seriousInjuriesOrIllnesses := 0, severeDisabilitiesOrDeaths := 0,
         otherSeriousPollution := .negated, otherSeriousCircumstances := .negated, aggravation := zeroAgg }
     routeArt338PollutionSentence.expected { base with illegalHazardousWasteKg := 2_999 } = none ∧
     routeArt338PollutionSentence.expected { base with illegalHazardousWasteKg := 3_000 } =
       some ⟨.environmentalPollution338, .upToThreeYearsOrDetention, .concurrentOrStandaloneFine, false⟩ ∧
     routeArt338PollutionSentence.expected
       { base with illegalHazardousWasteKg := 3_000, violatesStateRegulations := .negated } = none ∧
     routeArt338PollutionSentence.expected { base with illegalHazardousWasteKg := 99_999 } =
       some ⟨.environmentalPollution338, .upToThreeYearsOrDetention, .concurrentOrStandaloneFine, false⟩ ∧
     routeArt338PollutionSentence.expected { base with illegalHazardousWasteKg := 100_000 } =
       some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
     routeArt338PollutionSentence.expected
       { base with economics := { zeroEcon with illegalRevenueReceivedFen := 29_999_999 } } = none ∧
     routeArt338PollutionSentence.expected
       { base with economics := { zeroEcon with illegalRevenueReceivedFen := 30_000_000 } } =
       some ⟨.environmentalPollution338, .upToThreeYearsOrDetention, .concurrentOrStandaloneFine, false⟩ ∧
     routeArt338PollutionSentence.expected
       { base with economics := { zeroEcon with directPropertyDamageFen := 29_999_999 } } = none ∧
     routeArt338PollutionSentence.expected
       { base with economics := { zeroEcon with directPropertyDamageFen := 30_000_000 } } =
       some ⟨.environmentalPollution338, .upToThreeYearsOrDetention, .concurrentOrStandaloneFine, false⟩ ∧
     routeArt338PollutionSentence.expected
       { base with economics := { zeroEcon with illegalRevenueReceivedFen := 99_999_999 } } =
       some ⟨.environmentalPollution338, .upToThreeYearsOrDetention, .concurrentOrStandaloneFine, false⟩ ∧
     routeArt338PollutionSentence.expected
       { base with economics := { zeroEcon with illegalRevenueReceivedFen := 100_000_000 } } =
       some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
     routeArt338PollutionSentence.expected
       { base with economics := { zeroEcon with directPropertyDamageFen := 99_999_999 } } =
       some ⟨.environmentalPollution338, .upToThreeYearsOrDetention, .concurrentOrStandaloneFine, false⟩ ∧
     routeArt338PollutionSentence.expected
       { base with economics := { zeroEcon with directPropertyDamageFen := 100_000_000 } } =
       some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
     routeArt338PollutionSentence.expected
       { base with inHeavyPollutionWeatherAlert := .established,
                    exceedsTotalControlledAirPollutant := .established,
                    priorWeatherAlertAdminPenalties := 1,
                    economics := { zeroEcon with adminPenaltyWindowDates := (⟨2023, 8, 16⟩, ⟨2025, 8, 16⟩) } } = none ∧
     routeArt338PollutionSentence.expected
       { base with inHeavyPollutionWeatherAlert := .established,
                    exceedsTotalControlledAirPollutant := .established,
                    priorWeatherAlertAdminPenalties := 2,
                    economics := { zeroEcon with adminPenaltyWindowDates := (⟨2023, 8, 16⟩, ⟨2025, 8, 17⟩) } } = none ∧
     routeArt338PollutionSentence.expected
       { base with inHeavyPollutionWeatherAlert := .established,
                    exceedsTotalControlledAirPollutant := .established,
                    priorWeatherAlertAdminPenalties := 2,
                    economics := { zeroEcon with adminPenaltyWindowDates := (⟨2023, 8, 16⟩, ⟨2025, 8, 16⟩) } } =
       some ⟨.environmentalPollution338, .upToThreeYearsOrDetention, .concurrentOrStandaloneFine, false⟩ ∧
     routeArt338PollutionSentence.expected
       { base with dischargesRadioactiveInfectiousOrToxic := .established,
                    priorToxicDischargeAdminPenalties := 1,
                    economics := { zeroEcon with adminPenaltyWindowDates := (⟨2023, 8, 16⟩, ⟨2025, 8, 16⟩) } } = none ∧
     routeArt338PollutionSentence.expected
       { base with dischargesRadioactiveInfectiousOrToxic := .established,
                    priorToxicDischargeAdminPenalties := 2,
                    economics := { zeroEcon with adminPenaltyWindowDates := (⟨2023, 8, 16⟩, ⟨2025, 8, 16⟩) } } =
       some ⟨.environmentalPollution338, .upToThreeYearsOrDetention, .concurrentOrStandaloneFine, false⟩ ∧
     routeArt338PollutionSentence.expected { base with evacuatedRelocatedPeople := 4_999 } = none ∧
     routeArt338PollutionSentence.expected { base with evacuatedRelocatedPeople := 5_000 } =
       some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
     routeArt338PollutionSentence.expected { base with poisonedPeople := 29 } = none ∧
     routeArt338PollutionSentence.expected { base with poisonedPeople := 30 } =
       some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
     routeArt338PollutionSentence.expected
       { base with forestTreesDeadCubicMeters := 49, saplingsDeadCount := 2_499 } = none ∧
     routeArt338PollutionSentence.expected { base with forestTreesDeadCubicMeters := 50 } =
       some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
     routeArt338PollutionSentence.expected { base with saplingsDeadCount := 2_500 } =
       some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩) := by
  refine ⟨?_, ?_⟩
  · intro f
    dsimp only [routeArt338PollutionSentence]
    by_cases h3 : qualifiesArt338Tier3SevenYearsOrMore.expected f = .established <;>
    by_cases h2 : qualifiesArt338Tier2SeriousCircumstances.expected f = .established <;>
    by_cases h1 : qualifiesArt338Tier1SeriousPollution.expected f = .established <;>
    simp [h3, h2, h1]
  · decide

/-- 定理 6：集中式饮用水水源取水中断 12 小时以上在乡镇（第一档 `0..36`月）、县级城区（第二档 `36..84`月）与设区的市级城区重点保护区排毒（第三档 `84..180`月）间的三级行政跃升及 11 小时不入罪边界。 -/
theorem art338_drinkingWater12Hours_threeLevel_adminHierarchy_jump :
    let zeroEcon : PollutionEconomicAndWindowFacts := ⟨0, 0, 0, 0, 0, (⟨2024, 1, 1⟩, ⟨2024, 1, 1⟩)⟩
    let zeroAgg : PollutionAggravationFacts := ⟨.negated, .negated, .negated, .negated, .negated⟩
    let base : Art338PollutionFacts :=
      { violatesStateRegulations := .established, dischargesRadioactiveInfectiousOrToxic := .negated,
        inKeyProtectedZone := .negated, inStateMajorRiverOrLake := .negated, illegalHazardousWasteKg := 0,
        classIHeavyMetalLimit := 0, classIHeavyMetalActual := 0, classIIHeavyMetalLimit := 0, classIIHeavyMetalActual := 0,
        hasRegulatoryEvasionMethod := .negated, inHeavyPollutionWeatherAlert := .negated,
        exceedsTotalControlledAirPollutant := .negated, priorWeatherAlertAdminPenalties := 0,
        isKeyDischargePermitUnitStaff := .negated, tampersOrInterferesAutoMonitoring := .negated,
        dischargesAutoMonitoredPollutant := .negated, priorToxicDischargeAdminPenalties := 0,
        economics := zeroEcon, waterInterruptionLevel := none, waterInterruptionHours := 0,
        keyZoneEcoDegradationOrSevereWildlifeDamage := .negated, majorWaterEcoDegradationOrSevereAquaticDamage := .negated,
        keyZoneMainEcosystemSevereDegradationOrLandscapeDestroyed := .negated,
        keyZoneStateProtectedSpeciesOrHabitatSeverelyDestroyed := .negated, keyZoneOtherEspeciallySerious := .negated,
        majorWaterEcosystemSevereDegradation := .negated, majorWaterStateProtectedSpeciesSeverelyDestroyed := .negated,
        majorWaterOtherEspeciallySerious := .negated, permanentBasicFarmlandDestroyedMu := 0,
        publicWelfareForestDestroyedMu := 0, otherAgriLandDestroyedMu := 0, otherLandDestroyedMu := 0,
        forestTreesDeadCubicMeters := 0, saplingsDeadCount := 0, evacuatedRelocatedPeople := 0,
        poisonedPeople := 0, minorInjuries := 0, seriousInjuriesOrIllnesses := 0, severeDisabilitiesOrDeaths := 0,
        otherSeriousPollution := .negated, otherSeriousCircumstances := .negated, aggravation := zeroAgg }
    routeArt338PollutionSentence.expected
      { base with waterInterruptionLevel := some .townshipCentralized, waterInterruptionHours := 11 } = none ∧
    routeArt338PollutionSentence.expected
      { base with waterInterruptionLevel := some .townshipCentralized, waterInterruptionHours := 12 } =
      some ⟨.environmentalPollution338, .upToThreeYearsOrDetention, .concurrentOrStandaloneFine, false⟩ ∧
    routeArt338PollutionSentence.expected
      { base with waterInterruptionLevel := some .countyUrbanCentralized, waterInterruptionHours := 11 } = none ∧
    routeArt338PollutionSentence.expected
      { base with waterInterruptionLevel := some .countyUrbanCentralized, waterInterruptionHours := 12 } =
      some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    routeArt338PollutionSentence.expected
      { base with inKeyProtectedZone := .established,
                   dischargesRadioactiveInfectiousOrToxic := .established,
                   waterInterruptionLevel := some .prefecturalCityUrbanCentralized,
                   waterInterruptionHours := 11 } =
      some ⟨.environmentalPollution338, .upToThreeYearsOrDetention, .concurrentOrStandaloneFine, false⟩ ∧
    routeArt338PollutionSentence.expected
      { base with inKeyProtectedZone := .established,
                   dischargesRadioactiveInfectiousOrToxic := .established,
                   waterInterruptionLevel := some .prefecturalCityUrbanCentralized,
                   waterInterruptionHours := 12 } =
      some ⟨.environmentalPollution338, .sevenYearsOrMoreFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    routeArt338PollutionSentence.expected
      { base with inKeyProtectedZone := .established,
                   dischargesRadioactiveInfectiousOrToxic := .established,
                   keyZoneEcoDegradationOrSevereWildlifeDamage := .established } =
      some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    routeArt338PollutionSentence.expected
      { base with inStateMajorRiverOrLake := .established,
                   dischargesRadioactiveInfectiousOrToxic := .established,
                   majorWaterEcoDegradationOrSevereAquaticDamage := .established } =
      some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    routeArt338PollutionSentence.expected
      { base with inStateMajorRiverOrLake := .established,
                   dischargesRadioactiveInfectiousOrToxic := .established,
                   majorWaterEcosystemSevereDegradation := .established } =
      some ⟨.environmentalPollution338, .sevenYearsOrMoreFixedTerm, .mandatoryConcurrentFine, false⟩ := by
  decide

/-- 定理 7：农用地损毁与人身伤亡从第二档（`36..84`月）向第三档（`84..180`月）升格的非对称性：
永久基本农田 `[10, 49]` 亩属第二档、`≥ 50` 亩升第三档，而公益林地 `≥ 50` 亩单独仅属第二档；
轻伤 `≥ 3` 人或重伤 `[1, 2]` 人属第二档，重伤 `≥ 3` 人或严重残疾/死亡 `≥ 1` 人升第三档。 -/
theorem art338_farmland_and_casualty_tier2_to_tier3_asymmetry :
    let zeroEcon : PollutionEconomicAndWindowFacts := ⟨0, 0, 0, 0, 0, (⟨2024, 1, 1⟩, ⟨2024, 1, 1⟩)⟩
    let zeroAgg : PollutionAggravationFacts := ⟨.negated, .negated, .negated, .negated, .negated⟩
    let base : Art338PollutionFacts :=
      { violatesStateRegulations := .established, dischargesRadioactiveInfectiousOrToxic := .negated,
        inKeyProtectedZone := .negated, inStateMajorRiverOrLake := .negated, illegalHazardousWasteKg := 0,
        classIHeavyMetalLimit := 0, classIHeavyMetalActual := 0, classIIHeavyMetalLimit := 0, classIIHeavyMetalActual := 0,
        hasRegulatoryEvasionMethod := .negated, inHeavyPollutionWeatherAlert := .negated,
        exceedsTotalControlledAirPollutant := .negated, priorWeatherAlertAdminPenalties := 0,
        isKeyDischargePermitUnitStaff := .negated, tampersOrInterferesAutoMonitoring := .negated,
        dischargesAutoMonitoredPollutant := .negated, priorToxicDischargeAdminPenalties := 0,
        economics := zeroEcon, waterInterruptionLevel := none, waterInterruptionHours := 0,
        keyZoneEcoDegradationOrSevereWildlifeDamage := .negated, majorWaterEcoDegradationOrSevereAquaticDamage := .negated,
        keyZoneMainEcosystemSevereDegradationOrLandscapeDestroyed := .negated,
        keyZoneStateProtectedSpeciesOrHabitatSeverelyDestroyed := .negated, keyZoneOtherEspeciallySerious := .negated,
        majorWaterEcosystemSevereDegradation := .negated, majorWaterStateProtectedSpeciesSeverelyDestroyed := .negated,
        majorWaterOtherEspeciallySerious := .negated, permanentBasicFarmlandDestroyedMu := 0,
        publicWelfareForestDestroyedMu := 0, otherAgriLandDestroyedMu := 0, otherLandDestroyedMu := 0,
        forestTreesDeadCubicMeters := 0, saplingsDeadCount := 0, evacuatedRelocatedPeople := 0,
        poisonedPeople := 0, minorInjuries := 0, seriousInjuriesOrIllnesses := 0, severeDisabilitiesOrDeaths := 0,
        otherSeriousPollution := .negated, otherSeriousCircumstances := .negated, aggravation := zeroAgg }
    routeArt338PollutionSentence.expected
      { base with permanentBasicFarmlandDestroyedMu := 9,
                   publicWelfareForestDestroyedMu := 9,
                   otherAgriLandDestroyedMu := 19,
                   otherLandDestroyedMu := 49 } = none ∧
    routeArt338PollutionSentence.expected { base with permanentBasicFarmlandDestroyedMu := 10 } =
      some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    routeArt338PollutionSentence.expected { base with permanentBasicFarmlandDestroyedMu := 49 } =
      some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    routeArt338PollutionSentence.expected { base with permanentBasicFarmlandDestroyedMu := 50 } =
      some ⟨.environmentalPollution338, .sevenYearsOrMoreFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    routeArt338PollutionSentence.expected { base with publicWelfareForestDestroyedMu := 10 } =
      some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    routeArt338PollutionSentence.expected { base with publicWelfareForestDestroyedMu := 50 } =
      some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    routeArt338PollutionSentence.expected { base with otherAgriLandDestroyedMu := 20 } =
      some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    routeArt338PollutionSentence.expected { base with otherLandDestroyedMu := 50 } =
      some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    routeArt338PollutionSentence.expected { base with minorInjuries := 2 } = none ∧
    routeArt338PollutionSentence.expected { base with minorInjuries := 3 } =
      some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    routeArt338PollutionSentence.expected { base with seriousInjuriesOrIllnesses := 1 } =
      some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    routeArt338PollutionSentence.expected { base with seriousInjuriesOrIllnesses := 2 } =
      some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    routeArt338PollutionSentence.expected { base with seriousInjuriesOrIllnesses := 3 } =
      some ⟨.environmentalPollution338, .sevenYearsOrMoreFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    routeArt338PollutionSentence.expected { base with severeDisabilitiesOrDeaths := 1 } =
      some ⟨.environmentalPollution338, .sevenYearsOrMoreFixedTerm, .mandatoryConcurrentFine, false⟩ := by
  decide

/-- 定理 8：《法释〔2023〕7号》第4条进口固体废物重大损失准用桥（纯违法所得100万元不触发第4条第1项，须财产损失≥100万元或第2条第5至10项）及第5条五项法定从重处罚全称充要刻画。 -/
theorem fashi2023Arts4And5_importedWasteBridge_and_fiveAggravatingFactors_iff :
    (∀ a : PollutionAggravationFacts,
      hasFashi2023Art5Aggravation.expected a = .established ↔
        a.obstructingInspectionBelowArt277 = .established ∨
        a.inOrNearDenselyPopulatedArea = .established ∨
        a.duringEmergencyOrOrderedRectification = .established ∨
        a.licensedHazardousWasteEnterpriseViolating = .established ∨
        a.keyPermitEntityLackingDischargePermit = .established) ∧
    (
     let zeroEcon : PollutionEconomicAndWindowFacts := ⟨0, 0, 0, 0, 0, (⟨2024, 1, 1⟩, ⟨2024, 1, 1⟩)⟩
     let zeroAgg : PollutionAggravationFacts := ⟨.negated, .negated, .negated, .negated, .negated⟩
     let base : Art338PollutionFacts :=
       { violatesStateRegulations := .established, dischargesRadioactiveInfectiousOrToxic := .negated,
         inKeyProtectedZone := .negated, inStateMajorRiverOrLake := .negated, illegalHazardousWasteKg := 0,
         classIHeavyMetalLimit := 0, classIHeavyMetalActual := 0, classIIHeavyMetalLimit := 0, classIIHeavyMetalActual := 0,
         hasRegulatoryEvasionMethod := .negated, inHeavyPollutionWeatherAlert := .negated,
         exceedsTotalControlledAirPollutant := .negated, priorWeatherAlertAdminPenalties := 0,
         isKeyDischargePermitUnitStaff := .negated, tampersOrInterferesAutoMonitoring := .negated,
         dischargesAutoMonitoredPollutant := .negated, priorToxicDischargeAdminPenalties := 0,
         economics := zeroEcon, waterInterruptionLevel := none, waterInterruptionHours := 0,
         keyZoneEcoDegradationOrSevereWildlifeDamage := .negated, majorWaterEcoDegradationOrSevereAquaticDamage := .negated,
         keyZoneMainEcosystemSevereDegradationOrLandscapeDestroyed := .negated,
         keyZoneStateProtectedSpeciesOrHabitatSeverelyDestroyed := .negated, keyZoneOtherEspeciallySerious := .negated,
         majorWaterEcosystemSevereDegradation := .negated, majorWaterStateProtectedSpeciesSeverelyDestroyed := .negated,
         majorWaterOtherEspeciallySerious := .negated, permanentBasicFarmlandDestroyedMu := 0,
         publicWelfareForestDestroyedMu := 0, otherAgriLandDestroyedMu := 0, otherLandDestroyedMu := 0,
         forestTreesDeadCubicMeters := 0, saplingsDeadCount := 0, evacuatedRelocatedPeople := 0,
         poisonedPeople := 0, minorInjuries := 0, seriousInjuriesOrIllnesses := 0, severeDisabilitiesOrDeaths := 0,
         otherSeriousPollution := .negated, otherSeriousCircumstances := .negated, aggravation := zeroAgg }
     qualifiesFashi2023Art4ImportedWasteMajorHarm.expected
       { base with economics := { zeroEcon with illegalRevenueReceivedFen := 100_000_000,
                                                  directPropertyDamageFen := 99_999_999 } }
       .negated = .negated ∧
     qualifiesFashi2023Art4ImportedWasteMajorHarm.expected
       { base with economics := { zeroEcon with directPropertyDamageFen := 100_000_000 } }
       .negated = .established ∧
     qualifiesFashi2023Art4ImportedWasteMajorHarm.expected
       { base with waterInterruptionLevel := some .countyUrbanCentralized, waterInterruptionHours := 11 }
       .negated = .negated ∧
     qualifiesFashi2023Art4ImportedWasteMajorHarm.expected
       { base with waterInterruptionLevel := some .countyUrbanCentralized, waterInterruptionHours := 12 }
       .negated = .established ∧
     qualifiesFashi2023Art4ImportedWasteMajorHarm.expected
       { base with permanentBasicFarmlandDestroyedMu := 9,
                    publicWelfareForestDestroyedMu := 9,
                    otherAgriLandDestroyedMu := 19,
                    otherLandDestroyedMu := 49,
                    forestTreesDeadCubicMeters := 49,
                    saplingsDeadCount := 2_499,
                    evacuatedRelocatedPeople := 4_999,
                    poisonedPeople := 29,
                    minorInjuries := 2 }
       .negated = .negated ∧
     qualifiesFashi2023Art4ImportedWasteMajorHarm.expected
       { base with permanentBasicFarmlandDestroyedMu := 10 } .negated = .established ∧
     qualifiesFashi2023Art4ImportedWasteMajorHarm.expected
       { base with publicWelfareForestDestroyedMu := 10 } .negated = .established ∧
     qualifiesFashi2023Art4ImportedWasteMajorHarm.expected
       { base with otherAgriLandDestroyedMu := 20 } .negated = .established ∧
     qualifiesFashi2023Art4ImportedWasteMajorHarm.expected
       { base with otherLandDestroyedMu := 50 } .negated = .established ∧
     qualifiesFashi2023Art4ImportedWasteMajorHarm.expected
       { base with forestTreesDeadCubicMeters := 50 } .negated = .established ∧
     qualifiesFashi2023Art4ImportedWasteMajorHarm.expected
       { base with saplingsDeadCount := 2_500 } .negated = .established ∧
     qualifiesFashi2023Art4ImportedWasteMajorHarm.expected
       { base with evacuatedRelocatedPeople := 5_000 } .negated = .established ∧
     qualifiesFashi2023Art4ImportedWasteMajorHarm.expected
       { base with poisonedPeople := 30 } .negated = .established ∧
     qualifiesFashi2023Art4ImportedWasteMajorHarm.expected
       { base with seriousInjuriesOrIllnesses := 1 } .negated = .established ∧
     qualifiesFashi2023Art4ImportedWasteMajorHarm.expected
       { base with minorInjuries := 3 } .negated = .established ∧
     routeArt338PollutionSentence.expected
       { base with illegalHazardousWasteKg := 3_000,
                    aggravation := { zeroAgg with licensedHazardousWasteEnterpriseViolating := .established } } =
       some ⟨.environmentalPollution338, .upToThreeYearsOrDetention, .concurrentOrStandaloneFine, true⟩) := by
  refine ⟨?_, ?_⟩
  · intro a
    dsimp only [hasFashi2023Art5Aggravation]
    simp only [or_established_iff]
  · decide

/-! ## 三、自动监测篡改竞合择一重、无证危废经营分流、生态环境修复从宽与环保中介失范（第338条第2款、第229、285、286条 × 《法释〔2023〕7号》第6至12、18条） -/

/-- 《法释〔2023〕7号》第7至11条涉及的污染环境关联竞合与分流罪名结果。 -/
@[legal_model, legal_non_action] inductive PollutionConcurrenceOutcome where
  | pollutionArt338
  | computerSystemSabotageArt286Basic5Y
  | computerSystemSabotageArt286Aggravated5YPlus
  | illegalBusinessOrHeavierOtherCrime
  | counterfeitProductsOrOtherCrime
  | jointCrimePollutionAccompliceArt338
  | falseCertificateArt229Basic5Y
  | falseCertificateArt229MajorProject5To10Y
  | briberyOrHeavierConcurrentCrime
  | emissionCheatProgramToolArt285Para3
  | nonCrimeSignificantlyMinor
  deriving DecidableEq, Repr

@[legal_model] def pollutionConcurrenceOutcomes :
    LegalModel (List PollutionConcurrenceOutcome) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
        "2026-03-30", 11, "2"⟩,
        "实行排污许可重点管理的单位的人员，篡改、伪造自动监测数据或者干扰自动监测设施，排放化学需氧量、氨氮、总磷、总氮、二氧化硫、氮氧化物、颗粒物、挥发性有机物等国家规定自动监测的污染物，同时构成污染环境罪和破坏计算机信息系统罪的，依照处罚较重的规定定罪处罚。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 11, "1"⟩,
          "违反国家规定，针对环境质量监测系统实施下列行为，或者强令、指使、授意他人实施下列行为，后果严重的，应当依照刑法第二百八十六条的规定，以破坏计算机信息系统罪定罪处罚：\n（一）修改系统参数或者系统中存储、处理、传输的监测数据的；\n（二）干扰系统采样，致使监测数据因系统不能正常运行而严重失真的；\n（三）其他破坏环境质量监测系统的行为。"⟩,
        .relatedProvision, "针对环境质量监测系统修改参数数据或干扰采样后果严重的，以第286条破坏计算机信息系统罪定罪处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 7, "1"⟩,
          "无危险废物经营许可证从事收集、贮存、利用、处置危险废物经营活动，严重污染环境的，按照污染环境罪定罪处罚；同时构成非法经营罪的，依照处罚较重的规定定罪处罚。"⟩,
        .relatedProvision, "无证经营危险废物严重污染环境同时构成非法经营罪的，择一重处。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 7, "2"⟩,
          "实施前款规定的行为，不具有超标排放污染物、非法倾倒污染物或者其他违法造成环境污染的情形的，可以认定为非法经营情节显著轻微危害不大，不认为是犯罪；构成生产、销售伪劣产品等其他犯罪的，以其他犯罪论处。"⟩,
        .relatedProvision, "无证经营危废未造成环境污染的不作为非法经营罪处理；构成生产、销售伪劣产品等其他犯罪的以其他犯罪论处。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 8, "1"⟩,
          "明知他人无危险废物经营许可证，向其提供或者委托其收集、贮存、利用、处置危险废物，严重污染环境的，以共同犯罪论处。"⟩,
        .relatedProvision, "明知他人无危险废物经营许可证向其提供或委托收集贮存利用处置危废严重污染环境的，以共同犯罪论处。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 9, "1"⟩,
          "违反国家规定，排放、倾倒、处置含有毒害性、放射性、传染病病原体等物质的污染物，同时构成污染环境罪、非法处置进口的固体废物罪、投放危险物质罪等犯罪的，依照处罚较重的规定定罪处罚。"⟩,
        .relatedProvision, "同时构成污染环境罪、非法处置进口固体废物罪、投放危险物质罪等的，依照处罚较重的规定定罪处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 10, "1"⟩,
          "承担环境影响评价、环境监测、机动车排放检验、土壤污染调查评估、温室气体排放检验检测、排放报告编制或者核查等职责的中介组织的人员故意提供虚假证明文件，具有下列情形之一的，应当认定为刑法第二百二十九条第一款规定的“情节严重”：\n（一）违法所得三十万元以上的；\n（二）二年内曾因提供虚假证明文件受过二次以上行政处罚，又提供虚假证明文件的；\n（三）一年内提供虚假证明文件数量较大，且违法所得十万元以上的;\n（四）其他情节严重的情形。"⟩,
        .relatedProvision, "环评监测中介人员故意提供虚假证明文件情节严重的，依第229条第1款处五年以下并处罚金。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 10, "2"⟩,
          "实施前款规定的行为，在涉及公共安全的重大工程、项目中提供虚假的环境影响评价等证明文件，致使公共财产、国家和人民利益遭受特别重大损失的，应当依照刑法第二百二十九条第一款的规定，处五年以上十年以下有期徒刑，并处罚金。"⟩,
        .relatedProvision, "涉及公共安全重大工程项目提供虚假环评文件致特别重大损失的，依第229条第1款处五年以上十年以下并处罚金。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 10, "3"⟩,
          "实施前两款规定的行为，同时索取他人财物或者非法收受他人财物构成犯罪的，依照处罚较重的规定定罪处罚。"⟩,
        .relatedProvision, "同时索取或非法收受他人财物构成犯罪的，依照处罚较重的规定定罪处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 10, "4"⟩,
          "提供专门用于机动车排放检测作弊的程序、工具，符合刑法第二百八十五条第三款规定的，以提供侵入、非法控制计算机信息系统程序、工具罪定罪处罚。"⟩,
        .relatedProvision, "提供专门用于机动车排放检测作弊的程序、工具符合第285条第3款的，以提供侵入、非法控制计算机信息系统程序、工具罪定罪处罚。"⟩]
     methods := [.literal, .systematic]
     conclusion := "《法释〔2023〕7号》第7至11条构建了污染环境罪与破坏计算机信息系统罪、非法经营罪、伪劣产品罪、虚假证明文件罪、受贿犯罪及提供侵入非法控制计算机程序工具罪的完整竞合分流体系。"
     scopeNote := "择一重比较以两罪各自适用的法定最高刑（最高刑相同时比较法定最低刑及附加财产刑）为准。" },
   [.pollutionArt338,
    .computerSystemSabotageArt286Basic5Y,
    .computerSystemSabotageArt286Aggravated5YPlus,
    .illegalBusinessOrHeavierOtherCrime,
    .counterfeitProductsOrOtherCrime,
    .jointCrimePollutionAccompliceArt338,
    .falseCertificateArt229Basic5Y,
    .falseCertificateArt229MajorProject5To10Y,
    .briberyOrHeavierConcurrentCrime,
    .emissionCheatProgramToolArt285Para3,
    .nonCrimeSignificantlyMinor]⟩

@[legal_model] def pollutionConcurrenceOutcomeTerms :
    LegalModel.EnumerationMapping pollutionConcurrenceOutcomes :=
  { entries := [
      ("同时构成污染环境罪", [.pollutionArt338]),
      ("破坏计算机信息系统罪", [.computerSystemSabotageArt286Basic5Y]),
      ("修改系统参数", [.computerSystemSabotageArt286Aggravated5YPlus]),
      ("同时构成非法经营罪的", [.illegalBusinessOrHeavierOtherCrime]),
      ("生产、销售伪劣产品", [.counterfeitProductsOrOtherCrime]),
      ("以共同犯罪论处", [.jointCrimePollutionAccompliceArt338]),
      ("故意提供虚假证明文件", [.falseCertificateArt229Basic5Y]),
      ("五年以上十年以下有期徒刑", [.falseCertificateArt229MajorProject5To10Y]),
      ("索取他人财物或者非法收受", [.briberyOrHeavierConcurrentCrime]),
      ("机动车排放检测作弊的程序", [.emissionCheatProgramToolArt285Para3]),
      ("不认为是犯罪", [.nonCrimeSignificantlyMinor])] }

/-- 《法释〔2023〕7号》第6条与第12条生态环境修复责任履行后的四阶刑事/行刑衔接处置结果。 -/
@[legal_model, legal_non_action] inductive EcologicalRemediationDisposition where
  | decriminalizedNotACrime
  | nonProsecutionOrExemptionWithAdminTransfer
  | nonProsecutionOrExemptionNoAdminNeeded
  | lenientCriminalPunishment
  | standardCriminalPunishment
  deriving DecidableEq, Repr

@[legal_model] def ecologicalRemediationDispositions :
    LegalModel (List EcologicalRemediationDisposition) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
        "2026-03-30", 6, "1"⟩,
        "实施刑法第三百三十八条规定的行为，行为人积极履行生态环境修复责任的，可以从宽处罚。犯罪情节轻微的，可以不起诉或者免予刑事处罚；情节显著轻微危害不大的，不作为犯罪处理。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 12, "1"⟩,
          "对于实施本解释规定的相关行为被不起诉或者免予刑事处罚的行为人，需要给予行政处罚、政务处分或者其他处分的，依法移送有关主管机关处理。有关主管机关应当将处理结果及时通知人民检察院、人民法院。"⟩,
        .relatedProvision, "被不起诉或者免予刑事处罚的行为人需要给予行政处罚、政务处分或者其他处分的，依法移送有关主管机关处理。"⟩]
     methods := [.literal, .systematic]
     conclusion := "《法释〔2023〕7号》第6条联读第12条区分情节显著轻微不作为犯罪、犯罪情节轻微不起诉或免刑（按需移送行政/政务处分）、积极履行生态修复从宽处罚及常规刑事处罚。"
     scopeNote := "第12条要求有关主管机关将处理结果及时通知人民检察院、人民法院。" },
   [.decriminalizedNotACrime,
    .nonProsecutionOrExemptionWithAdminTransfer,
    .nonProsecutionOrExemptionNoAdminNeeded,
    .lenientCriminalPunishment,
    .standardCriminalPunishment]⟩

@[legal_model] def ecologicalRemediationDispositionTerms :
    LegalModel.EnumerationMapping ecologicalRemediationDispositions :=
  { entries := [
      ("不作为犯罪处理", [.decriminalizedNotACrime]),
      ("移送有关主管机关处理", [.nonProsecutionOrExemptionWithAdminTransfer]),
      ("不起诉或者免予刑事处罚", [.nonProsecutionOrExemptionNoAdminNeeded]),
      ("可以从宽处罚", [.lenientCriminalPunishment]),
      ("实施刑法第三百三十八条", [.standardCriminalPunishment])] }

/-- 《法释〔2023〕7号》第11条自动监测设施篡改干扰与环境质量监测系统破坏案件事实。 -/
@[legal_model] structure AutoMonitoringConcurrenceFacts where
  targetsEnvQualityMonitoringSystem : FactStatus
  isKeyDischargeUnitAutoMonitoringTamper : FactStatus
  art338EstablishedTier : Option Art338SeverityTier
  art286SeriousConsequence : FactStatus
  art286EspeciallySeriousConsequence : FactStatus
  isMonitoringMaintenanceOrOperationStaff : FactStatus
  deriving DecidableEq, Repr

/-- 《法释〔2023〕7号》第7、8、18、19条第4款无危险废物经营许可证经营及委托处置案件事实。 -/
@[legal_model] structure UnlicensedHazardousWasteFacts where
  lacksHazardousWasteLicense : FactStatus
  exceedsHazardousWasteLicenseScope : FactStatus
  causesPollutionOrOverStandardOrIllegalDumping : FactStatus
  severelyPollutesEnvironment : FactStatus
  constitutesIllegalBusinessArt225 : FactStatus
  art225CarriesHeavierPenaltyThanArt338 : FactStatus
  constitutesCounterfeitOrOtherCrime : FactStatus
  isEntrustorKnowingUnlicensed : FactStatus
  deriving DecidableEq, Repr

/-- 《办理环境污染刑事案件适用法律若干问题的解释》（原版 `法释〔2023〕7号`，2023-08-15 施行）
第10条所涉两个规范版本：
- `original2023_08_15`：2023-08-15 施行原版（`法释〔2023〕7号`，第10条第1款仅列明违法所得30万元与二年内2次行政处罚两项量化门槛及兜底项，不含第4款机动车排放检测作弊程序工具条款）；
- `amended2026_03_30`：经《修改决定》（`法释〔2026〕4号`，2026-03-30 施行）修正并重新公布版（第10条第1款新增第3项“一年内提供虚假证明文件数量较大，且违法所得十万元以上”，并新增第4款机动车排放检测作弊程序工具转致第285条第3款）。 -/
@[legal_model, legal_non_action] inductive EnvPollutionJIEdition where
  | original2023_08_15
  | amended2026_03_30
  deriving DecidableEq, Repr

@[legal_model] def envPollutionJIEditions :
    LegalModel (List EnvPollutionJIEdition) :=
  ⟨{ source := ⟨⟨.pending "fashi_2026_4" "最高人民法院、最高人民检察院关于修改《最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释》的决定",
        "2026-03-30", 3, "1"⟩,
        "三、将第十条第一款修改为：“承担环境影响评价、环境监测、机动车排放检验、土壤污染调查评估、温室气体排放检验检测、排放报告编制或者核查等职责的中介组织的人员故意提供虚假证明文件，具有下列情形之一的，应当认定为刑法第二百二十九条第一款规定的‘情节严重’：\n“（一）违法所得三十万元以上的；\n“（二）二年内曾因提供虚假证明文件受过二次以上行政处罚，又提供虚假证明文件的；\n“（三）一年内提供虚假证明文件数量较大，且违法所得十万元以上的;\n“（四）其他情节严重的情形。”\n增加一款，作为第十条第四款：“提供专门用于机动车排放检测作弊的程序、工具，符合刑法第二百八十五条第三款规定的，以提供侵入、非法控制计算机信息系统程序、工具罪定罪处罚。”"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2026_4" "最高人民法院、最高人民检察院关于修改《最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释》的决定",
          "2026-03-30", 1, "1"⟩,
          "根据司法实践，现决定对《最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释》（法释〔2023〕7号）作如下修改：\n一、将第一条第七项修改为：“实行排污许可重点管理的单位的人员，篡改、伪造自动监测数据或者干扰自动监测设施，排放化学需氧量、氨氮、总磷、总氮、二氧化硫、氮氧化物、颗粒物、挥发性有机物等国家规定自动监测的污染物的；”。"⟩,
        .relatedProvision, "《法释〔2026〕4号》修改决定引言明确其修改对象为原《法释〔2023〕7号》。"⟩,
       ⟨⟨⟨.pending "fashi_2026_4" "最高人民法院、最高人民检察院关于修改《最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释》的决定",
          "2026-03-30", 4, "2"⟩,
          "本决定自2026年3月30日起施行。\n根据本决定，《最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释》作相应修改后，重新公布。"⟩,
        .relatedProvision, "《法释〔2026〕4号》自2026年3月30日起施行并同步重新公布修正后的《解释》。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2023-08-15", 20, "1"⟩,
          "本解释自2023年8月15日起施行。本解释施行后，《最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释》（法释〔2016〕29号）同时废止；之前发布的司法解释与本解释不一致的，以本解释为准。"⟩,
        .relatedProvision, "原《法释〔2023〕7号》自2023年8月15日起施行。"⟩]
     methods := [.literal, .historical]
     conclusion := "《环境污染刑事案件解释》存在2023-08-15施行的原版（法释〔2023〕7号）与经《修改决定》（法释〔2026〕4号）修正后自2026-03-30施行的重新公布版两个规范版本。"
     scopeNote := "重新公布文本未另编新文号，修正本身以《法释〔2026〕4号》公布并自2026-03-30起施行；两版本对第10条列明入罪门槛须分别核验。" },
   [.original2023_08_15,
    .amended2026_03_30]⟩

@[legal_model] def envPollutionJIEditionTerms :
    LegalModel.EnumerationMapping envPollutionJIEditions :=
  { entries := [
      ("法释〔2023〕7号", [.original2023_08_15]),
      ("2026年3月30日起施行", [.amended2026_03_30])] }

/-- 《法释〔2023〕7号》（含 2023-08-15 原版与 2026-03-30 经《法释〔2026〕4号》修正重公布版）第10条环保中介组织人员虚假证明文件与机动车排放作弊工具案件事实。 -/
@[legal_model] structure EnvIntermediaryFacts where
  providesDedicatedEmissionCheatToolArt285_3 : FactStatus
  intentionallyProvidesFalseEnvCertificate : FactStatus
  illegalGainFen : Nat
  priorFalseCertAdminPenalties : Nat
  falseCertAdminPenaltyWindowDates : Ymd × Ymd
  largeQuantityWithinOneYear : FactStatus
  inMajorPublicSafetyProjectEspeciallyMajorLoss : FactStatus
  solicitsOrAcceptsBribeConstitutingHeavierCrime : FactStatus
  deriving DecidableEq, Repr

/-- 《法释〔2023〕7号》（经《法释〔2026〕4号》修正，2026-03-30 施行）第11条联读第338条第2款与第286条：环境质量监测系统破坏与实行排污许可重点管理的单位人员自动监测篡改竞合择一重及运维人员从重裁决。
返回 `(适用罪名结果, 是否依第11条第3款对监测运维人员依法从重处罚)`。 -/
@[legal_model] def evaluateAutoMonitoringConcurrence :
    LegalModel (AutoMonitoringConcurrenceFacts → Option PollutionConcurrenceOutcome × Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
        "2026-03-30", 11, "2"⟩,
        "实行排污许可重点管理的单位的人员，篡改、伪造自动监测数据或者干扰自动监测设施，排放化学需氧量、氨氮、总磷、总氮、二氧化硫、氮氧化物、颗粒物、挥发性有机物等国家规定自动监测的污染物，同时构成污染环境罪和破坏计算机信息系统罪的，依照处罚较重的规定定罪处罚。"⟩
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 338 "2"
        "有前款行为，同时构成其他犯罪的，依照处罚较重的规定定罪处罚。",
        .relatedProvision, "第338条第2款：有前款行为，同时构成其他犯罪的，依照处罚较重的规定定罪处罚。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 286 "1"
        "违反国家规定，对计算机信息系统功能进行删除、修改、增加、干扰，造成计算机信息系统不能正常运行，后果严重的，处五年以下有期徒刑或者拘役；后果特别严重的，处五年以上有期徒刑。",
        .relatedProvision, "第286条第1款：后果严重的处五年以下有期徒刑或者拘役（0..60月）；后果特别严重的处五年以上有期徒刑（60..180月，无罚金）。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 286 "2"
        "违反国家规定，对计算机信息系统中存储、处理或者传输的数据和应用程序进行删除、修改、增加的操作，后果严重的，依照前款的规定处罚。",
        .relatedProvision, "第286条第2款：删除、修改、增加计算机信息系统数据后果严重的，依照第1款处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 11, "1"⟩,
          "违反国家规定，针对环境质量监测系统实施下列行为，或者强令、指使、授意他人实施下列行为，后果严重的，应当依照刑法第二百八十六条的规定，以破坏计算机信息系统罪定罪处罚：\n（一）修改系统参数或者系统中存储、处理、传输的监测数据的；\n（二）干扰系统采样，致使监测数据因系统不能正常运行而严重失真的；\n（三）其他破坏环境质量监测系统的行为。"⟩,
        .relatedProvision, "破坏环境质量监测系统后果严重的以破坏计算机信息系统罪定罪处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 11, "3"⟩,
          "从事环境监测设施维护、运营的人员实施或者参与实施篡改、伪造自动监测数据、干扰自动监测设施、破坏环境质量监测系统等行为的，依法从重处罚。"⟩,
        .relatedProvision, "从事环境监测设施维护、运营的人员实施或者参与实施的，依法从重处罚。"⟩]
     methods := [.literal, .systematic]
     conclusion := "实行排污许可重点管理的单位人员篡改自动监测排污同时构成第338条与第286条时：第338条第一档（上限36月）轻于第286条基本档（上限60月）故择第286条；第338条第二档（上限84月）重于第286条基本档（60月）但轻于第286条加重档（上限180月）；第338条第三档（84..180月并处罚金）起刑点与附加刑均重于第286条加重档（60..180月无罚金）故择第338条；监测设施维护运营人员参与的一律从重。"
     scopeNote := "单纯针对环境质量监测系统实施破坏不构成第338条的，直接按第286条两档定罪。" },
   fun f =>
     let art286Agg := f.art286EspeciallySeriousConsequence == .established
     let art286Basic := f.art286SeriousConsequence == .established
     let outcome : Option PollutionConcurrenceOutcome :=
       if f.isKeyDischargeUnitAutoMonitoringTamper == .established then
         match f.art338EstablishedTier with
         | some .tier3SevenYearsOrMore => some .pollutionArt338
         | some .tier2SeriousCircumstances3To7Y =>
           if art286Agg then some .computerSystemSabotageArt286Aggravated5YPlus
           else some .pollutionArt338
         | some .tier1SeriousPollutionUpTo3Y =>
           if art286Agg then some .computerSystemSabotageArt286Aggravated5YPlus
           else if art286Basic then some .computerSystemSabotageArt286Basic5Y
           else some .pollutionArt338
         | none =>
           if art286Agg then some .computerSystemSabotageArt286Aggravated5YPlus
           else if art286Basic then some .computerSystemSabotageArt286Basic5Y
           else none
       else if f.targetsEnvQualityMonitoringSystem == .established then
         if art286Agg then some .computerSystemSabotageArt286Aggravated5YPlus
         else if art286Basic then some .computerSystemSabotageArt286Basic5Y
         else none
       else
         none
     (outcome, outcome.isSome && (f.isMonitoringMaintenanceOrOperationStaff == .established))⟩

/-- 《法释〔2023〕7号》第7、8、18条与第19条第4款：无危险废物经营许可证（含超出经营范围）从事危废经营或明知无证委托处置的分流。
返回 `(本条路径适用状态, 具体分流结果)`，严格区分三类非入罪出口：
- `(.established, some .nonCrimeSignificantlyMinor)`：仅在无证/超范围经营且明确“不具有超标排放、非法倾倒或其他违法造成环境污染情形”且不构伪劣产品等他罪时，依第7条第2款输出；
- `(.negated, none)`：持证未超范围等情形使本无证路径不适用（不断言第6条或第7条第2款轻微非罪）；
- `(.undetermined, none)`：许可证状态、是否严重污染或是否造成污染待核（保守挂起，不误判为轻微非罪）。 -/
@[legal_model] def evaluateUnlicensedHazardousWaste :
    LegalModel (UnlicensedHazardousWasteFacts → FactStatus × Option PollutionConcurrenceOutcome) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
        "2026-03-30", 7, "1"⟩,
        "无危险废物经营许可证从事收集、贮存、利用、处置危险废物经营活动，严重污染环境的，按照污染环境罪定罪处罚；同时构成非法经营罪的，依照处罚较重的规定定罪处罚。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 7, "2"⟩,
          "实施前款规定的行为，不具有超标排放污染物、非法倾倒污染物或者其他违法造成环境污染的情形的，可以认定为非法经营情节显著轻微危害不大，不认为是犯罪；构成生产、销售伪劣产品等其他犯罪的，以其他犯罪论处。"⟩,
        .relatedProvision, "不具有超标排放、非法倾倒或其他违法造成环境污染情形的，可认定非法经营情节显著轻微不认为是犯罪；构成伪劣产品等其他犯罪的以其他犯罪论处。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 8, "1"⟩,
          "明知他人无危险废物经营许可证，向其提供或者委托其收集、贮存、利用、处置危险废物，严重污染环境的，以共同犯罪论处。"⟩,
        .relatedProvision, "明知他人无危险废物经营许可证向其提供或委托收集贮存利用处置危废严重污染环境的，以共同犯罪论处。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 18, "1"⟩,
          "无危险废物经营许可证，以营利为目的，从危险废物中提取物质作为原材料或者燃料，并具有超标排放污染物、非法倾倒污染物或者其他违法造成环境污染的情形的行为，应当认定为“非法处置危险废物”。"⟩,
        .relatedProvision, "无证以营利为目的从危废提取物质作原料燃料并违法造成环境污染的，认定为非法处置危险废物。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 19, "4"⟩,
          "本解释所称“无危险废物经营许可证”，是指未取得危险废物经营许可证，或者超出危险废物经营许可证的经营范围。"⟩,
        .relatedProvision, "“无危险废物经营许可证”包括未取得许可证或者超出许可证经营范围。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 9, "1"⟩,
          "违反国家规定，排放、倾倒、处置含有毒害性、放射性、传染病病原体等物质的污染物，同时构成污染环境罪、非法处置进口的固体废物罪、投放危险物质罪等犯罪的，依照处罚较重的规定定罪处罚。"⟩,
        .relatedProvision, "排毒同时构成其他更重犯罪的择一重处。"⟩]
     methods := [.literal, .systematic]
     conclusion := "未取得或超出危废经营许可证范围：明知无证委托且严重污染环境成立共同犯罪，严重程度待核返回待核、明确否定返回本路径不适用；自行无证经营且严重污染环境择一重处；明确无环境污染且不构他罪时依第7条第2款返回情节显著轻微不认为犯罪；持合法许可证且未超范围返回本无证路径不适用，许可证状态待核返回待核，绝不在缺少轻微事实时输出轻微非罪。"
     scopeNote := "返回 `(.negated, none)` 仅表示第7、8条无证路径不适用，返回 `(.undetermined, none)` 表示关键要件待核，二者均不输出第6条或第7条第2款轻微非罪结论。" },
   fun f =>
     let unlicensedStatus := f.lacksHazardousWasteLicense.or f.exceedsHazardousWasteLicenseScope
     if unlicensedStatus == .negated then
       (.negated, none)
     else if unlicensedStatus == .undetermined then
       (.undetermined, none)
     else if f.isEntrustorKnowingUnlicensed == .established then
       match f.severelyPollutesEnvironment with
       | .established => (.established, some .jointCrimePollutionAccompliceArt338)
       | .negated => (.negated, none)
       | .undetermined => (.undetermined, none)
     else if f.severelyPollutesEnvironment == .established then
       if (f.constitutesIllegalBusinessArt225 == .established) &&
          (f.art225CarriesHeavierPenaltyThanArt338 == .established) then
         (.established, some .illegalBusinessOrHeavierOtherCrime)
       else
         (.established, some .pollutionArt338)
     else if f.causesPollutionOrOverStandardOrIllegalDumping == .negated then
       if f.constitutesCounterfeitOrOtherCrime == .established then
         (.established, some .counterfeitProductsOrOtherCrime)
       else if f.constitutesCounterfeitOrOtherCrime == .negated then
         (.established, some .nonCrimeSignificantlyMinor)
       else
         (.undetermined, none)
     else if f.constitutesCounterfeitOrOtherCrime == .established then
       (.established, some .counterfeitProductsOrOtherCrime)
     else if f.severelyPollutesEnvironment == .undetermined ||
             f.causesPollutionOrOverStandardOrIllegalDumping == .undetermined ||
             f.isEntrustorKnowingUnlicensed == .undetermined then
       (.undetermined, none)
     else
       (.negated, none)⟩

/-- 《法释〔2023〕7号》第6条与第12条：积极履行生态环境修复责任从宽、免罚与行刑衔接移送核验。 -/
@[legal_model] def evaluateEcologicalRemediationLeniency :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → EcologicalRemediationDisposition) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
        "2026-03-30", 6, "1"⟩,
        "实施刑法第三百三十八条规定的行为，行为人积极履行生态环境修复责任的，可以从宽处罚。犯罪情节轻微的，可以不起诉或者免予刑事处罚；情节显著轻微危害不大的，不作为犯罪处理。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 12, "1"⟩,
          "对于实施本解释规定的相关行为被不起诉或者免予刑事处罚的行为人，需要给予行政处罚、政务处分或者其他处分的，依法移送有关主管机关处理。有关主管机关应当将处理结果及时通知人民检察院、人民法院。"⟩,
        .relatedProvision, "被不起诉或免予刑事处罚需要给予行政处罚、政务处分或其他处分的，依法移送有关主管机关处理。"⟩]
     methods := [.literal, .systematic]
     conclusion := "情节显著轻微危害不大的直接不作为犯罪处理；犯罪情节轻微的不起诉或免予刑事处罚，并根据是否需行政/政务处分决定是否依法移送主管机关；一般犯罪积极履行生态环境修复责任的可以从宽处罚。"
     scopeNote := "四个输入依次为：是否情节显著轻微危害不大、是否犯罪情节轻微、是否积极履行生态环境修复责任、免刑后是否需给予行政处罚或政务处分。" },
   fun significantlyMinor minorCrime activeRemediation needsAdminSanction =>
     if significantlyMinor == .established then
       .decriminalizedNotACrime
     else if minorCrime == .established then
       if needsAdminSanction == .established then
         .nonProsecutionOrExemptionWithAdminTransfer
       else
         .nonProsecutionOrExemptionNoAdminNeeded
     else if activeRemediation == .established then
       .lenientCriminalPunishment
     else
       .standardCriminalPunishment⟩

/-- 《法释〔2023〕7号》（区分 2023-08-15 原版与经《法释〔2026〕4号》修正、2026-03-30 施行重公布版）第10条联读刑法第229条第1款、第285条第3款：
- `original2023_08_15`（2023-08-15 原版）：第10条第1款明确列举的门槛仅含“违法所得三十万元以上”与“二年内曾因提供虚假证明文件受过二次以上行政处罚，又提供虚假证明文件”两项，不含2026年新增的“一年内数量较大且违法所得十万元以上”第3项，亦不含2026年新增的第4款机动车排放作弊程序工具条款；
- `amended2026_03_30`（2026-03-30 修正重公布版）：第10条第1款增列第3项“一年内提供虚假证明文件数量较大，且违法所得十万元以上”，并增设第4款机动车排放检测作弊程序工具按第285条第3款定罪；重大工程特别重大损失升5至10年与同时受贿择一重两版均适用。 -/
@[legal_model] def evaluateEnvIntermediaryAndCheatTools :
    LegalModel (EnvPollutionJIEdition → EnvIntermediaryFacts → Option PollutionConcurrenceOutcome) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
        "2026-03-30", 10, "1"⟩,
        "承担环境影响评价、环境监测、机动车排放检验、土壤污染调查评估、温室气体排放检验检测、排放报告编制或者核查等职责的中介组织的人员故意提供虚假证明文件，具有下列情形之一的，应当认定为刑法第二百二十九条第一款规定的“情节严重”：\n（一）违法所得三十万元以上的；\n（二）二年内曾因提供虚假证明文件受过二次以上行政处罚，又提供虚假证明文件的；\n（三）一年内提供虚假证明文件数量较大，且违法所得十万元以上的;\n（四）其他情节严重的情形。"⟩
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 229 "1"
        "承担资产评估、验资、验证、会计、审计、法律服务、保荐、安全评价、环境影响评价、环境监测等职责的中介组织的人员故意提供虚假证明文件，情节严重的，处五年以下有期徒刑或者拘役，并处罚金；有下列情形之一的，处五年以上十年以下有期徒刑，并处罚金：",
        .relatedProvision, "第229条第1款：环评、环境监测等中介人员故意提供虚假证明文件情节严重的处五年以下并处罚金，特别重大损失处五至十年并处罚金。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 285 "2"
        "违反国家规定，侵入前款规定以外的计算机信息系统或者采用其他技术手段，获取该计算机信息系统中存储、处理或者传输的数据，或者对该计算机信息系统实施非法控制，情节严重的，处三年以下有期徒刑或者拘役，并处或者单处罚金；情节特别严重的，处三年以上七年以下有期徒刑，并处罚金。",
        .relatedProvision, "第285条第2款规定侵入、非法控制计算机信息系统罪三年以下与三至七年两档刑罚。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 285 "3"
        "提供专门用于侵入、非法控制计算机信息系统的程序、工具，或者明知他人实施侵入、非法控制计算机信息系统的违法犯罪行为而为其提供程序、工具，情节严重的，依照前款的规定处罚。",
        .relatedProvision, "第285条第3款规定提供专门用于侵入、非法控制计算机信息系统的程序、工具罪依照第2款处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 10, "2"⟩,
          "实施前款规定的行为，在涉及公共安全的重大工程、项目中提供虚假的环境影响评价等证明文件，致使公共财产、国家和人民利益遭受特别重大损失的，应当依照刑法第二百二十九条第一款的规定，处五年以上十年以下有期徒刑，并处罚金。"⟩,
        .relatedProvision, "涉及公共安全重大工程项目提供虚假环评等证明文件致特别重大损失的，处五年以上十年以下有期徒刑并处罚金。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 10, "3"⟩,
          "实施前两款规定的行为，同时索取他人财物或者非法收受他人财物构成犯罪的，依照处罚较重的规定定罪处罚。"⟩,
        .relatedProvision, "同时索取或非法收受他人财物构成犯罪的，依照处罚较重的规定定罪处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 10, "4"⟩,
          "提供专门用于机动车排放检测作弊的程序、工具，符合刑法第二百八十五条第三款规定的，以提供侵入、非法控制计算机信息系统程序、工具罪定罪处罚。"⟩,
        .relatedProvision, "2026-03-30 新增第10条第4款：提供专门用于机动车排放检测作弊的程序、工具符合第285条第3款的，以提供侵入、非法控制计算机信息系统程序、工具罪定罪处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2026_4" "最高人民法院、最高人民检察院关于修改《最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释》的决定",
          "2026-03-30", 3, "1"⟩,
          "三、将第十条第一款修改为：“承担环境影响评价、环境监测、机动车排放检验、土壤污染调查评估、温室气体排放检验检测、排放报告编制或者核查等职责的中介组织的人员故意提供虚假证明文件，具有下列情形之一的，应当认定为刑法第二百二十九条第一款规定的‘情节严重’：\n“（一）违法所得三十万元以上的；\n“（二）二年内曾因提供虚假证明文件受过二次以上行政处罚，又提供虚假证明文件的；\n“（三）一年内提供虚假证明文件数量较大，且违法所得十万元以上的;\n“（四）其他情节严重的情形。”\n增加一款，作为第十条第四款：“提供专门用于机动车排放检测作弊的程序、工具，符合刑法第二百八十五条第三款规定的，以提供侵入、非法控制计算机信息系统程序、工具罪定罪处罚。”"⟩,
        .relatedProvision, "《法释〔2026〕4号》第3项于2026-03-30新增第10条第1款第3项及第10条第4款。"⟩,
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2023-08-15", 10, "1"⟩,
          "承担环境影响评价、环境监测、温室气体排放检验检测、排放报告编制或者核查等职责的中介组织的人员故意提供虚假证明文件，具有下列情形之一的，应当认定为刑法第二百二十九条第一款规定的“情节严重”：\n（一）违法所得三十万元以上的；\n（二）二年内曾因提供虚假证明文件受过二次以上行政处罚，又提供虚假证明文件的；\n（三）其他情节严重的情形。"⟩,
        .relatedProvision, "2023-08-15 原版《法释〔2023〕7号》第10条第1款仅列明30万元违法所得与二年内二次行政处罚又犯两项量化标准及兜底项。"⟩]
     methods := [.literal, .systematic, .historical]
     conclusion := "按规范版本分流：2026-03-30 修正重公布版支持第10条第4款机动车排放检测作弊程序工具按第285条第3款定罪，以及第10条第1款30万元违法所得、二年内2次行政处罚又犯或“一年内数量较大且违法所得10万元”三项列明门槛进入第229条第1款基本档（0..60月+罚金）；2023-08-15 原版第10条第1款仅核验30万元违法所得与二年内2次行政处罚又犯两项列明门槛，不得借2026年新增第3项使10万元案件径行跨入基本档；两版均保留重大工程特别重大损失升5至10年与同时受贿择一重。"
     scopeNote := "违法所得按整数分（10万元 = 10_000_000分，30万元 = 30_000_000分）及公历二年内（addYearsClamped? 2）精确核验；2023-08-15 原版返回 none 仅表示未触及原版第10条第1款明确列举门槛，不排斥另行核查原版第1款第3项兜底“其他情节严重的情形”、单行适用刑法第285条第3款或跨期从旧兼从轻时间效力。" },
   fun edition f =>
     if edition == .amended2026_03_30 && f.providesDedicatedEmissionCheatToolArt285_3 == .established then
       some .emissionCheatProgramToolArt285Para3
     else if f.intentionallyProvidesFalseEnvCertificate != .established then
       none
     else
       let withinTwoYears :=
         match f.falseCertAdminPenaltyWindowDates.1.addYearsClamped? 2 with
         | none => false
         | some exp =>
           f.falseCertAdminPenaltyWindowDates.2.valid &&
           f.falseCertAdminPenaltyWindowDates.1.le f.falseCertAdminPenaltyWindowDates.2 &&
           f.falseCertAdminPenaltyWindowDates.2.le exp
       let added2026VolumeAnd100k :=
         match edition with
         | .original2023_08_15 => false
         | .amended2026_03_30 =>
           (f.largeQuantityWithinOneYear == .established) && decide (10_000_000 ≤ f.illegalGainFen)
       let seriousPlot :=
         decide (30_000_000 ≤ f.illegalGainFen) ||
         (decide (2 ≤ f.priorFalseCertAdminPenalties) && withinTwoYears) ||
         added2026VolumeAnd100k
       if !seriousPlot && (f.inMajorPublicSafetyProjectEspeciallyMajorLoss != .established) then
         none
       else if f.solicitsOrAcceptsBribeConstitutingHeavierCrime == .established then
         some .briberyOrHeavierConcurrentCrime
       else if f.inMajorPublicSafetyProjectEspeciallyMajorLoss == .established then
         some .falseCertificateArt229MajorProject5To10Y
       else
         some .falseCertificateArt229Basic5Y⟩

/-- 定理 9：《法释〔2023〕7号》（经《法释〔2026〕4号》修正，2026-03-30 施行重公布版）第11条自动监测数据篡改与环境质量监测系统破坏竞合择一重跨档翻转及第三方运维人员必从重充要定理。 -/
theorem fashi2023Art11_autoMonitoring_art338_vs_art286_heavierProvision_and_operatorAggravation_iff :
    (∀ f : AutoMonitoringConcurrenceFacts,
      (evaluateAutoMonitoringConcurrence.expected f).2 = true ↔
        (evaluateAutoMonitoringConcurrence.expected f).1.isSome = true ∧
        f.isMonitoringMaintenanceOrOperationStaff = .established) ∧
    evaluateAutoMonitoringConcurrence.expected
      ⟨.negated, .established, some .tier1SeriousPollutionUpTo3Y, .established, .negated, .negated⟩ =
      (some .computerSystemSabotageArt286Basic5Y, false) ∧
    evaluateAutoMonitoringConcurrence.expected
      ⟨.negated, .established, some .tier1SeriousPollutionUpTo3Y, .negated, .negated, .established⟩ =
      (some .pollutionArt338, true) ∧
    evaluateAutoMonitoringConcurrence.expected
      ⟨.negated, .established, some .tier2SeriousCircumstances3To7Y, .established, .negated, .established⟩ =
      (some .pollutionArt338, true) ∧
    evaluateAutoMonitoringConcurrence.expected
      ⟨.negated, .established, some .tier2SeriousCircumstances3To7Y, .established, .established, .negated⟩ =
      (some .computerSystemSabotageArt286Aggravated5YPlus, false) ∧
    evaluateAutoMonitoringConcurrence.expected
      ⟨.negated, .established, some .tier3SevenYearsOrMore, .established, .established, .established⟩ =
      (some .pollutionArt338, true) ∧
    evaluateAutoMonitoringConcurrence.expected
      ⟨.established, .negated, none, .established, .negated, .established⟩ =
      (some .computerSystemSabotageArt286Basic5Y, true) ∧
    evaluateAutoMonitoringConcurrence.expected
      ⟨.established, .negated, none, .established, .established, .negated⟩ =
      (some .computerSystemSabotageArt286Aggravated5YPlus, false) ∧
    evaluateAutoMonitoringConcurrence.expected
      ⟨.established, .negated, none, .negated, .negated, .established⟩ =
      (none, false) ∧
    evaluateAutoMonitoringConcurrence.expected
      ⟨.negated, .negated, none, .established, .established, .established⟩ =
      (none, false) := by
  refine ⟨?_, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩
  intro f
  dsimp only [evaluateAutoMonitoringConcurrence]
  simp [Bool.and_eq_true]

/-- 定理 10：《法释〔2023〕7号》（经《法释〔2026〕4号》修正，2026-03-30 施行重公布版）第7、8、18、19(4)条无证（或超范围）经营危废的污染实害门禁、明知无证委托共犯与待核/路径不适用/明确显著轻微三类非入罪出口严格分离充要刻画。 -/
theorem fashi2023Arts7_8_18_unlicensedHazardousWaste_pollutionGate_and_knowingEntrustmentAccomplice_iff :
    (∀ f : UnlicensedHazardousWasteFacts,
      evaluateUnlicensedHazardousWaste.expected f = (.established, some .jointCrimePollutionAccompliceArt338) ↔
        (f.lacksHazardousWasteLicense = .established ∨ f.exceedsHazardousWasteLicenseScope = .established) ∧
        f.isEntrustorKnowingUnlicensed = .established ∧
        f.severelyPollutesEnvironment = .established) ∧
    (∀ f : UnlicensedHazardousWasteFacts,
      evaluateUnlicensedHazardousWaste.expected f = (.established, some .nonCrimeSignificantlyMinor) →
        (f.lacksHazardousWasteLicense = .established ∨ f.exceedsHazardousWasteLicenseScope = .established) ∧
        f.isEntrustorKnowingUnlicensed ≠ .established ∧
        f.severelyPollutesEnvironment ≠ .established ∧
        f.causesPollutionOrOverStandardOrIllegalDumping = .negated ∧
        f.constitutesCounterfeitOrOtherCrime = .negated) ∧
    -- 明确无污染、不构他罪的自行无证经营 → 依第7条第2款返回明确显著轻微非罪
    evaluateUnlicensedHazardousWaste.expected
      ⟨.established, .negated, .negated, .negated, .established, .established, .negated, .negated⟩ =
      (.established, some .nonCrimeSignificantlyMinor) ∧
    evaluateUnlicensedHazardousWaste.expected
      ⟨.established, .negated, .negated, .negated, .established, .negated, .established, .negated⟩ =
      (.established, some .counterfeitProductsOrOtherCrime) ∧
    evaluateUnlicensedHazardousWaste.expected
      ⟨.negated, .established, .established, .established, .established, .negated, .negated, .negated⟩ =
      (.established, some .pollutionArt338) ∧
    evaluateUnlicensedHazardousWaste.expected
      ⟨.established, .negated, .established, .established, .established, .established, .negated, .negated⟩ =
      (.established, some .illegalBusinessOrHeavierOtherCrime) ∧
    evaluateUnlicensedHazardousWaste.expected
      ⟨.negated, .established, .established, .established, .negated, .negated, .negated, .established⟩ =
      (.established, some .jointCrimePollutionAccompliceArt338) ∧
    -- 审查反例 1：明知无证委托、已造成污染但严重程度待核（其余罪排除）→ 保持待核，不得输出轻微非罪
    evaluateUnlicensedHazardousWaste.expected
      ⟨.established, .negated, .established, .undetermined, .negated, .negated, .negated, .established⟩ =
      (.undetermined, none) ∧
    -- 审查反例 2：许可证状态待核 → 保持待核，不得输出轻微非罪
    evaluateUnlicensedHazardousWaste.expected
      ⟨.undetermined, .negated, .established, .established, .negated, .negated, .negated, .established⟩ =
      (.undetermined, none) ∧
    -- 审查反例 3：明确持证且未超范围 → 本无证路径不适用，不得输出轻微非罪
    evaluateUnlicensedHazardousWaste.expected
      ⟨.negated, .negated, .established, .established, .established, .established, .negated, .established⟩ =
      (.negated, none) := by
  refine ⟨?_, ?_, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩
  · intro f
    rcases f with ⟨lacks, exceeds, causes, sev, il225, h225, cft, entr⟩
    unfold evaluateUnlicensedHazardousWaste
    dsimp only
    cases lacks <;> cases exceeds <;> cases entr <;> cases sev <;>
      simp [FactStatus.or] <;>
      repeat (first | split | simp_all)
  · intro f
    rcases f with ⟨lacks, exceeds, causes, sev, il225, h225, cft, entr⟩
    unfold evaluateUnlicensedHazardousWaste
    dsimp only
    cases lacks <;> cases exceeds <;> cases entr <;> cases sev <;>
      simp [FactStatus.or] <;>
      repeat (first | split | simp_all)

/-- 定理 11：《法释〔2023〕7号》（经《法释〔2026〕4号》修正，2026-03-30 施行重公布版）第6条与第12条积极履行生态环境修复责任从宽、轻微免罚及行刑衔接移送全称充要刻画。 -/
theorem fashi2023Arts6And12_ecologicalRemediation_leniency_exemption_and_adminTransfer_iff :
    (∀ (sigMinor minor activeRem adminNeed : FactStatus),
      (evaluateEcologicalRemediationLeniency.expected sigMinor minor activeRem adminNeed =
        .decriminalizedNotACrime ↔ sigMinor = .established) ∧
      (evaluateEcologicalRemediationLeniency.expected sigMinor minor activeRem adminNeed =
        .nonProsecutionOrExemptionWithAdminTransfer ↔
        sigMinor ≠ .established ∧ minor = .established ∧ adminNeed = .established) ∧
      (evaluateEcologicalRemediationLeniency.expected sigMinor minor activeRem adminNeed =
        .nonProsecutionOrExemptionNoAdminNeeded ↔
        sigMinor ≠ .established ∧ minor = .established ∧ adminNeed ≠ .established) ∧
      (evaluateEcologicalRemediationLeniency.expected sigMinor minor activeRem adminNeed =
        .lenientCriminalPunishment ↔
        sigMinor ≠ .established ∧ minor ≠ .established ∧ activeRem = .established)) := by
  intro sigMinor minor activeRem adminNeed
  cases sigMinor <;> cases minor <;> cases activeRem <;> cases adminNeed <;> decide

/-- 定理 12a：《法释〔2023〕7号》（经《法释〔2026〕4号》第3项修正，2026-03-30 施行重公布版）第10条环保中介虚假证明文件全称充要定理：
对任意 `EnvIntermediaryFacts`，精确刻画第4款机动车排放作弊程序工具转致第285条第3款、第1款三项列明入罪门槛（30万元违法所得、公历二年内二次行政处罚又犯、2026年新增“一年内数量较大且违法所得10万元”）、第2款重大工程升档与第3款受贿择一重，并校验全部 ±1 分与跨闰年对年对日临界点。 -/
theorem fashi2026No4_art10_envIntermediary_amended2026_enumeratedThresholds_iff :
    (∀ f : EnvIntermediaryFacts,
      let withinTwoYears : Bool :=
        match f.falseCertAdminPenaltyWindowDates.1.addYearsClamped? 2 with
        | none => false
        | some exp =>
          f.falseCertAdminPenaltyWindowDates.2.valid &&
          f.falseCertAdminPenaltyWindowDates.1.le f.falseCertAdminPenaltyWindowDates.2 &&
          f.falseCertAdminPenaltyWindowDates.2.le exp
      let serious2026 : Prop :=
        30_000_000 ≤ f.illegalGainFen ∨
        (2 ≤ f.priorFalseCertAdminPenalties ∧ withinTwoYears = true) ∨
        (f.largeQuantityWithinOneYear = .established ∧ 10_000_000 ≤ f.illegalGainFen)
      (evaluateEnvIntermediaryAndCheatTools.expected .amended2026_03_30 f =
          some .emissionCheatProgramToolArt285Para3 ↔
        f.providesDedicatedEmissionCheatToolArt285_3 = .established) ∧
      (evaluateEnvIntermediaryAndCheatTools.expected .amended2026_03_30 f =
          some .falseCertificateArt229Basic5Y ↔
        f.providesDedicatedEmissionCheatToolArt285_3 ≠ .established ∧
        f.intentionallyProvidesFalseEnvCertificate = .established ∧
        serious2026 ∧
        f.solicitsOrAcceptsBribeConstitutingHeavierCrime ≠ .established ∧
        f.inMajorPublicSafetyProjectEspeciallyMajorLoss ≠ .established) ∧
      (evaluateEnvIntermediaryAndCheatTools.expected .amended2026_03_30 f =
          some .falseCertificateArt229MajorProject5To10Y ↔
        f.providesDedicatedEmissionCheatToolArt285_3 ≠ .established ∧
        f.intentionallyProvidesFalseEnvCertificate = .established ∧
        f.solicitsOrAcceptsBribeConstitutingHeavierCrime ≠ .established ∧
        f.inMajorPublicSafetyProjectEspeciallyMajorLoss = .established) ∧
      (evaluateEnvIntermediaryAndCheatTools.expected .amended2026_03_30 f =
          some .briberyOrHeavierConcurrentCrime ↔
        f.providesDedicatedEmissionCheatToolArt285_3 ≠ .established ∧
        f.intentionallyProvidesFalseEnvCertificate = .established ∧
        (serious2026 ∨ f.inMajorPublicSafetyProjectEspeciallyMajorLoss = .established) ∧
        f.solicitsOrAcceptsBribeConstitutingHeavierCrime = .established)) ∧
    (let d0 : Ymd × Ymd := (⟨2024, 1, 1⟩, ⟨2024, 1, 1⟩)
     evaluateEnvIntermediaryAndCheatTools.expected .amended2026_03_30
       ⟨.established, .negated, 0, 0, d0, .negated, .negated, .negated⟩ =
       some .emissionCheatProgramToolArt285Para3 ∧
     evaluateEnvIntermediaryAndCheatTools.expected .amended2026_03_30
       ⟨.negated, .negated, 50_000_000, 3, (⟨2024, 1, 1⟩, ⟨2024, 6, 1⟩), .established, .established, .negated⟩ = none ∧
     evaluateEnvIntermediaryAndCheatTools.expected .amended2026_03_30
       ⟨.negated, .established, 29_999_999, 1, (⟨2023, 8, 16⟩, ⟨2025, 8, 16⟩), .negated, .negated, .negated⟩ = none ∧
     evaluateEnvIntermediaryAndCheatTools.expected .amended2026_03_30
       ⟨.negated, .established, 30_000_000, 0, d0, .negated, .negated, .negated⟩ =
       some .falseCertificateArt229Basic5Y ∧
     evaluateEnvIntermediaryAndCheatTools.expected .amended2026_03_30
       ⟨.negated, .established, 9_999_999, 0, d0, .established, .negated, .negated⟩ = none ∧
     evaluateEnvIntermediaryAndCheatTools.expected .amended2026_03_30
       ⟨.negated, .established, 10_000_000, 0, d0, .established, .negated, .negated⟩ =
       some .falseCertificateArt229Basic5Y ∧
     evaluateEnvIntermediaryAndCheatTools.expected .amended2026_03_30
       ⟨.negated, .established, 0, 2, (⟨2023, 8, 16⟩, ⟨2025, 8, 17⟩), .negated, .negated, .negated⟩ = none ∧
     evaluateEnvIntermediaryAndCheatTools.expected .amended2026_03_30
       ⟨.negated, .established, 0, 2, (⟨2023, 8, 16⟩, ⟨2025, 8, 16⟩), .negated, .negated, .negated⟩ =
       some .falseCertificateArt229Basic5Y ∧
     evaluateEnvIntermediaryAndCheatTools.expected .amended2026_03_30
       ⟨.negated, .established, 0, 0, d0, .negated, .established, .negated⟩ =
       some .falseCertificateArt229MajorProject5To10Y ∧
     evaluateEnvIntermediaryAndCheatTools.expected .amended2026_03_30
       ⟨.negated, .established, 30_000_000, 0, d0, .negated, .established, .established⟩ =
       some .briberyOrHeavierConcurrentCrime) := by
  refine ⟨?_, by decide⟩
  intro f
  dsimp only [evaluateEnvIntermediaryAndCheatTools]
  generalize
    (match f.falseCertAdminPenaltyWindowDates.1.addYearsClamped? 2 with
    | none => false
    | some exp =>
      f.falseCertAdminPenaltyWindowDates.2.valid &&
      f.falseCertAdminPenaltyWindowDates.1.le f.falseCertAdminPenaltyWindowDates.2 &&
      f.falseCertAdminPenaltyWindowDates.2.le exp) = w
  by_cases hCheat : f.providesDedicatedEmissionCheatToolArt285_3 = .established
  · simp [hCheat]
  · have hCheatB : (f.providesDedicatedEmissionCheatToolArt285_3 == .established) = false :=
      beq_false_of_ne hCheat
    by_cases hInt : f.intentionallyProvidesFalseEnvCertificate = .established
    · by_cases hMaj : f.inMajorPublicSafetyProjectEspeciallyMajorLoss = .established
      · by_cases hBri : f.solicitsOrAcceptsBribeConstitutingHeavierCrime = .established
        · simp [hCheat, hCheatB, hInt, hMaj, hBri]
        · have hBriB : (f.solicitsOrAcceptsBribeConstitutingHeavierCrime == .established) = false :=
            beq_false_of_ne hBri
          simp [hCheat, hCheatB, hInt, hMaj, hBri, hBriB]
      · have hMajB : (f.inMajorPublicSafetyProjectEspeciallyMajorLoss == .established) = false :=
          beq_false_of_ne hMaj
        have hMajNeB : (f.inMajorPublicSafetyProjectEspeciallyMajorLoss != .established) = true := by
          simp [bne, hMajB]
        by_cases hBri : f.solicitsOrAcceptsBribeConstitutingHeavierCrime = .established
        · by_cases hSer : (decide (30_000_000 ≤ f.illegalGainFen) ||
            (decide (2 ≤ f.priorFalseCertAdminPenalties) && w) ||
            ((f.largeQuantityWithinOneYear == .established) && decide (10_000_000 ≤ f.illegalGainFen))) = true
          · have hSerP : 30_000_000 ≤ f.illegalGainFen ∨
              (2 ≤ f.priorFalseCertAdminPenalties ∧ w = true) ∨
              (f.largeQuantityWithinOneYear = .established ∧ 10_000_000 ≤ f.illegalGainFen) := by
              simpa [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, or_assoc] using hSer
            simp [hCheat, hCheatB, hInt, hMaj, hMajNeB, hBri, hSer, hSerP]
          · have hSerF : (decide (30_000_000 ≤ f.illegalGainFen) ||
              (decide (2 ≤ f.priorFalseCertAdminPenalties) && w) ||
              ((f.largeQuantityWithinOneYear == .established) && decide (10_000_000 ≤ f.illegalGainFen))) = false :=
              Bool.eq_false_iff.mpr hSer
            have hSerNP : ¬(30_000_000 ≤ f.illegalGainFen ∨
              (2 ≤ f.priorFalseCertAdminPenalties ∧ w = true) ∨
              (f.largeQuantityWithinOneYear = .established ∧ 10_000_000 ≤ f.illegalGainFen)) := by
              intro hp
              apply hSer
              simpa [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, or_assoc] using hp
            simp [hCheat, hCheatB, hInt, hMaj, hMajNeB, hBri, hSerF, hSerNP]
        · have hBriB : (f.solicitsOrAcceptsBribeConstitutingHeavierCrime == .established) = false :=
            beq_false_of_ne hBri
          by_cases hSer : (decide (30_000_000 ≤ f.illegalGainFen) ||
            (decide (2 ≤ f.priorFalseCertAdminPenalties) && w) ||
            ((f.largeQuantityWithinOneYear == .established) && decide (10_000_000 ≤ f.illegalGainFen))) = true
          · have hSerP : 30_000_000 ≤ f.illegalGainFen ∨
              (2 ≤ f.priorFalseCertAdminPenalties ∧ w = true) ∨
              (f.largeQuantityWithinOneYear = .established ∧ 10_000_000 ≤ f.illegalGainFen) := by
              simpa [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, or_assoc] using hSer
            simp [hCheat, hCheatB, hInt, hMaj, hMajB, hMajNeB, hBri, hBriB, hSer, hSerP]
          · have hSerF : (decide (30_000_000 ≤ f.illegalGainFen) ||
              (decide (2 ≤ f.priorFalseCertAdminPenalties) && w) ||
              ((f.largeQuantityWithinOneYear == .established) && decide (10_000_000 ≤ f.illegalGainFen))) = false :=
              Bool.eq_false_iff.mpr hSer
            have hSerNP : ¬(30_000_000 ≤ f.illegalGainFen ∨
              (2 ≤ f.priorFalseCertAdminPenalties ∧ w = true) ∨
              (f.largeQuantityWithinOneYear = .established ∧ 10_000_000 ≤ f.illegalGainFen)) := by
              intro hp
              apply hSer
              simpa [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, or_assoc] using hp
            simp [hCheat, hCheatB, hInt, hMaj, hMajNeB, hBri, hSerF, hSerNP]
    · have hIntB : (f.intentionallyProvidesFalseEnvCertificate != .established) = true := by
        simp [bne, beq_false_of_ne hInt]
      simp [hCheat, hCheatB, hInt, hIntB]

/-- 定理 12b：2023-08-15 原版《法释〔2023〕7号》与 2026-03-30 修正版《法释〔2026〕4号》第10条列明门槛分版全称定理及 99,999.99 元对 10 万元回归：
1. 对任意 `EnvIntermediaryFacts`，2023-08-15 原版第10条第1款仅认“违法所得30万元以上”与“二年内二次行政处罚又犯”两项列明门槛，对 `largeQuantityWithinOneYear` 严格无关，且不经第10条第4款触发机动车排放作弊程序工具分支；
2. 对任意“一年内提供虚假证明文件数量较大”且违法所得落入 `[10_000_000, 30_000_000)` 分区间、无二年二次行政处罚/重大工程/受贿重罪情形的案件，2023-08-15 原版返回 `none`（不得借2026年新增项径行跨档），2026-03-30 修正版返回第229条基本档；
3. 固定“一年内数量较大”，违法所得在 `9_999_999` 分（99,999.99元）与 `10_000_000` 分（10万元）间变化时，2023-08-15 原版均不借新列举项跨入基本档，直至 `30_000_000` 分（30万元）方触及原版第10条第1款第1项。 -/
theorem fashi2023No7_vs_fashi2026No4_art10_envIntermediary_editionSplit_and_100kRegression :
    (∀ f : EnvIntermediaryFacts,
      let withinTwoYears : Bool :=
        match f.falseCertAdminPenaltyWindowDates.1.addYearsClamped? 2 with
        | none => false
        | some exp =>
          f.falseCertAdminPenaltyWindowDates.2.valid &&
          f.falseCertAdminPenaltyWindowDates.1.le f.falseCertAdminPenaltyWindowDates.2 &&
          f.falseCertAdminPenaltyWindowDates.2.le exp
      let serious2023 : Prop :=
        30_000_000 ≤ f.illegalGainFen ∨
        (2 ≤ f.priorFalseCertAdminPenalties ∧ withinTwoYears = true)
      (evaluateEnvIntermediaryAndCheatTools.expected .original2023_08_15 f ≠
          some .emissionCheatProgramToolArt285Para3) ∧
      (evaluateEnvIntermediaryAndCheatTools.expected .original2023_08_15 f =
          some .falseCertificateArt229Basic5Y ↔
        f.intentionallyProvidesFalseEnvCertificate = .established ∧
        serious2023 ∧
        f.solicitsOrAcceptsBribeConstitutingHeavierCrime ≠ .established ∧
        f.inMajorPublicSafetyProjectEspeciallyMajorLoss ≠ .established) ∧
      (∀ v : FactStatus,
        evaluateEnvIntermediaryAndCheatTools.expected .original2023_08_15
          { f with largeQuantityWithinOneYear := v } =
        evaluateEnvIntermediaryAndCheatTools.expected .original2023_08_15 f)) ∧
    (∀ f : EnvIntermediaryFacts,
      f.providesDedicatedEmissionCheatToolArt285_3 ≠ .established →
      f.intentionallyProvidesFalseEnvCertificate = .established →
      f.largeQuantityWithinOneYear = .established →
      10_000_000 ≤ f.illegalGainFen →
      f.illegalGainFen < 30_000_000 →
      f.priorFalseCertAdminPenalties < 2 →
      f.inMajorPublicSafetyProjectEspeciallyMajorLoss ≠ .established →
      f.solicitsOrAcceptsBribeConstitutingHeavierCrime ≠ .established →
      evaluateEnvIntermediaryAndCheatTools.expected .original2023_08_15 f = none ∧
      evaluateEnvIntermediaryAndCheatTools.expected .amended2026_03_30 f =
        some .falseCertificateArt229Basic5Y) ∧
    (let d0 : Ymd × Ymd := (⟨2024, 1, 1⟩, ⟨2024, 1, 1⟩)
     evaluateEnvIntermediaryAndCheatTools.expected .original2023_08_15
       ⟨.negated, .established, 9_999_999, 0, d0, .established, .negated, .negated⟩ = none ∧
     evaluateEnvIntermediaryAndCheatTools.expected .original2023_08_15
       ⟨.negated, .established, 10_000_000, 0, d0, .established, .negated, .negated⟩ = none ∧
     evaluateEnvIntermediaryAndCheatTools.expected .original2023_08_15
       ⟨.negated, .established, 29_999_999, 0, d0, .established, .negated, .negated⟩ = none ∧
     evaluateEnvIntermediaryAndCheatTools.expected .original2023_08_15
       ⟨.negated, .established, 30_000_000, 0, d0, .established, .negated, .negated⟩ =
       some .falseCertificateArt229Basic5Y ∧
     evaluateEnvIntermediaryAndCheatTools.expected .amended2026_03_30
       ⟨.negated, .established, 9_999_999, 0, d0, .established, .negated, .negated⟩ = none ∧
     evaluateEnvIntermediaryAndCheatTools.expected .amended2026_03_30
       ⟨.negated, .established, 10_000_000, 0, d0, .established, .negated, .negated⟩ =
       some .falseCertificateArt229Basic5Y) := by
  refine ⟨?_, ?_, by decide⟩
  · intro f
    dsimp only [evaluateEnvIntermediaryAndCheatTools]
    refine ⟨?_, ?_, fun _ => rfl⟩
    · generalize
        (match f.falseCertAdminPenaltyWindowDates.1.addYearsClamped? 2 with
        | none => false
        | some exp =>
          f.falseCertAdminPenaltyWindowDates.2.valid &&
          f.falseCertAdminPenaltyWindowDates.1.le f.falseCertAdminPenaltyWindowDates.2 &&
          f.falseCertAdminPenaltyWindowDates.2.le exp) = w
      by_cases hInt : f.intentionallyProvidesFalseEnvCertificate = .established
      · have hIntB : (f.intentionallyProvidesFalseEnvCertificate != .established) = false := by
          simp [hInt]
        by_cases hMaj : f.inMajorPublicSafetyProjectEspeciallyMajorLoss = .established
        · by_cases hBri : f.solicitsOrAcceptsBribeConstitutingHeavierCrime = .established
          · simp [hIntB, hMaj, hBri]
          · simp [hIntB, hMaj, beq_false_of_ne hBri]
        · have hMajB : (f.inMajorPublicSafetyProjectEspeciallyMajorLoss == .established) = false :=
            beq_false_of_ne hMaj
          have hMajNeB : (f.inMajorPublicSafetyProjectEspeciallyMajorLoss != .established) = true := by
            simp [bne, hMajB]
          by_cases hSer : (decide (30_000_000 ≤ f.illegalGainFen) ||
              (decide (2 ≤ f.priorFalseCertAdminPenalties) && w)) = true
          · by_cases hBri : f.solicitsOrAcceptsBribeConstitutingHeavierCrime = .established
            · simp [hIntB, hMajNeB, hSer, hBri]
            · simp [hIntB, hMajB, hMajNeB, hSer, beq_false_of_ne hBri]
          · have hSerF : (decide (30_000_000 ≤ f.illegalGainFen) ||
                (decide (2 ≤ f.priorFalseCertAdminPenalties) && w)) = false :=
              Bool.eq_false_iff.mpr hSer
            simp [hIntB, hMajNeB, hSerF]
      · have hIntB : (f.intentionallyProvidesFalseEnvCertificate != .established) = true := by
          simp [bne, beq_false_of_ne hInt]
        simp [hIntB]
    · generalize
        (match f.falseCertAdminPenaltyWindowDates.1.addYearsClamped? 2 with
        | none => false
        | some exp =>
          f.falseCertAdminPenaltyWindowDates.2.valid &&
          f.falseCertAdminPenaltyWindowDates.1.le f.falseCertAdminPenaltyWindowDates.2 &&
          f.falseCertAdminPenaltyWindowDates.2.le exp) = w
      by_cases hInt : f.intentionallyProvidesFalseEnvCertificate = .established
      · by_cases hMaj : f.inMajorPublicSafetyProjectEspeciallyMajorLoss = .established
        · by_cases hBri : f.solicitsOrAcceptsBribeConstitutingHeavierCrime = .established
          · simp [hInt, hMaj, hBri]
          · simp [hInt, hMaj, hBri, beq_false_of_ne hBri]
        · have hMajB : (f.inMajorPublicSafetyProjectEspeciallyMajorLoss == .established) = false :=
            beq_false_of_ne hMaj
          have hMajNeB : (f.inMajorPublicSafetyProjectEspeciallyMajorLoss != .established) = true := by
            simp [bne, hMajB]
          by_cases hBri : f.solicitsOrAcceptsBribeConstitutingHeavierCrime = .established
          · by_cases hSer : (decide (30_000_000 ≤ f.illegalGainFen) ||
                (decide (2 ≤ f.priorFalseCertAdminPenalties) && w)) = true
            · simp [hInt, hMaj, hMajNeB, hBri, hSer]
            · have hSerF : (decide (30_000_000 ≤ f.illegalGainFen) ||
                  (decide (2 ≤ f.priorFalseCertAdminPenalties) && w)) = false :=
                Bool.eq_false_iff.mpr hSer
              simp [hInt, hMaj, hMajNeB, hBri, hSerF]
          · have hBriB : (f.solicitsOrAcceptsBribeConstitutingHeavierCrime == .established) = false :=
              beq_false_of_ne hBri
            by_cases hSer : (decide (30_000_000 ≤ f.illegalGainFen) ||
                (decide (2 ≤ f.priorFalseCertAdminPenalties) && w)) = true
            · have hSerP : 30_000_000 ≤ f.illegalGainFen ∨
                (2 ≤ f.priorFalseCertAdminPenalties ∧ w = true) := by
                simpa [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] using hSer
              simp [hInt, hMaj, hMajB, hMajNeB, hBri, hBriB, hSer, hSerP]
            · have hSerF : (decide (30_000_000 ≤ f.illegalGainFen) ||
                  (decide (2 ≤ f.priorFalseCertAdminPenalties) && w)) = false :=
                Bool.eq_false_iff.mpr hSer
              have hSerNP : ¬(30_000_000 ≤ f.illegalGainFen ∨
                (2 ≤ f.priorFalseCertAdminPenalties ∧ w = true)) := by
                intro hp
                apply hSer
                simpa [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] using hp
              simp [hInt, hMaj, hMajNeB, hBri, hSerF, hSerNP]
      · have hIntB : (f.intentionallyProvidesFalseEnvCertificate != .established) = true := by
          simp [bne, beq_false_of_ne hInt]
        simp [hInt, hIntB]
  · intro f hCheat hInt hVol h10 hLt30 hLt2 hMaj hBri
    dsimp only [evaluateEnvIntermediaryAndCheatTools]
    have hCheatB : (f.providesDedicatedEmissionCheatToolArt285_3 == .established) = false :=
      beq_false_of_ne hCheat
    have hMajB : (f.inMajorPublicSafetyProjectEspeciallyMajorLoss == .established) = false :=
      beq_false_of_ne hMaj
    have hMajNeB : (f.inMajorPublicSafetyProjectEspeciallyMajorLoss != .established) = true := by
      simp [bne, hMajB]
    have hBriB : (f.solicitsOrAcceptsBribeConstitutingHeavierCrime == .established) = false :=
      beq_false_of_ne hBri
    have hNot30 : ¬ (30_000_000 ≤ f.illegalGainFen) := by omega
    have hNot2 : ¬ (2 ≤ f.priorFalseCertAdminPenalties) := by omega
    simp [hCheatB, hInt, hVol, h10, hNot30, hNot2, hMajB, hMajNeB, hBriB]

/-! ## 四、第343条非法采矿罪与破坏性采矿罪：保护性矿区 2:1 减半、5 倍升格、共生伴生矿豁免、河道海砂、初犯修复免罚与劳务免责（《法释〔2016〕25号》第1至16条） -/

/-- 《法释〔2016〕25号》第2条界定的五类“未取得采矿许可证”情形。 -/
@[legal_model, legal_non_action] inductive UnlicensedMiningForm where
  | noMiningLicense
  | licenseCanceledRevokedOrAnnulled
  | exceedingLicensedAreaOrRange
  | exceedingLicensedMineralSpecies
  | otherUnlicensedMiningForm
  deriving DecidableEq, Repr

@[legal_model] def unlicensedMiningForms :
    LegalModel (List UnlicensedMiningForm) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
        "2016-12-01", 2, "1"⟩,
        "具有下列情形之一的，应当认定为刑法第三百四十三条第一款规定的“未取得采矿许可证”：\n（一）无许可证的；\n（二）许可证被注销、吊销、撤销的；\n（三）超越许可证规定的矿区范围或者开采范围的；\n（四）超出许可证规定的矿种的（共生、伴生矿种除外）；\n（五）其他未取得许可证的情形。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 1, "1"⟩,
          "违反《中华人民共和国矿产资源法》《中华人民共和国水法》等法律、行政法规有关矿产资源开发、利用、保护和管理的规定的，应当认定为刑法第三百四十三条规定的“违反矿产资源法的规定”。"⟩,
        .relatedProvision, "第1条确认违反《矿产资源法》《水法》等法律法规有关矿产资源开发利用保护管理规定的均属“违反矿产资源法的规定”。"⟩]
     methods := [.literal, .systematic]
     conclusion := "《法释〔2016〕25号》第2条将“未取得采矿许可证”细化为无许可证、被注销吊销撤销、越界开采、超矿种开采（共生伴生矿种除外）及其他未获许可五种情形。"
     scopeNote := "第4项明文将“共生、伴生矿种”排除在超出许可证规定矿种之外。" },
   [.noMiningLicense,
    .licenseCanceledRevokedOrAnnulled,
    .exceedingLicensedAreaOrRange,
    .exceedingLicensedMineralSpecies,
    .otherUnlicensedMiningForm]⟩

@[legal_model] def unlicensedMiningFormTerms :
    LegalModel.EnumerationMapping unlicensedMiningForms :=
  { entries := [
      ("无许可证的", [.noMiningLicense]),
      ("被注销、吊销、撤销的", [.licenseCanceledRevokedOrAnnulled]),
      ("超越许可证规定的矿区", [.exceedingLicensedAreaOrRange]),
      ("超出许可证规定的矿种", [.exceedingLicensedMineralSpecies]),
      ("其他未取得许可证", [.otherUnlicensedMiningForm])] }

/-- 《法释〔2016〕25号》第3条与第6条区分的四类采矿场域与特定矿种属性。 -/
@[legal_model, legal_non_action] inductive MiningZoneCategory where
  | generalMiningZone
  | statePlannedOrImportantValueZone
  | protectiveSpecificMineralSpecies
  | forbiddenMiningZoneOrPeriod
  deriving DecidableEq, Repr

@[legal_model] def miningZoneCategories :
    LegalModel (List MiningZoneCategory) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
        "2016-12-01", 3, "1"⟩,
        "实施非法采矿行为，具有下列情形之一的，应当认定为刑法第三百四十三条第一款规定的“情节严重”：\n（一）开采的矿产品价值或者造成矿产资源破坏的价值在十万元至三十万元以上的；\n（二）在国家规划矿区、对国民经济具有重要价值的矿区采矿，开采国家规定实行保护性开采的特定矿种，或者在禁采区、禁采期内采矿，开采的矿产品价值或者造成矿产资源破坏的价值在五万元至十五万元以上的；\n（三）二年内曾因非法采矿受过两次以上行政处罚，又实施非法采矿行为的；\n（四）造成生态环境严重损害的；\n（五）其他情节严重的情形。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 6, "1"⟩,
          "造成矿产资源破坏的价值在五十万元至一百万元以上，或者造成国家规划矿区、对国民经济具有重要价值的矿区和国家规定实行保护性开采的特定矿种资源破坏的价值在二十五万元至五十万元以上的，应当认定为刑法第三百四十三条第二款规定的“造成矿产资源严重破坏”。"⟩,
        .relatedProvision, "第6条破坏性采矿罪对国家规划矿区、对国民经济具有重要价值的矿区和保护性开采特定矿种同样实行减半入罪数额。"⟩]
     methods := [.literal, .systematic]
     conclusion := "非法采矿与破坏性采矿按场域与矿种区分一般矿区、国家规划或对国民经济具有重要价值矿区、保护性开采特定矿种及禁采区禁采期。"
     scopeNote := "第3条第1款第2项涵盖后三类（含禁采区、禁采期），第6条破坏性采矿减半条款涵盖国家规划矿区、重要价值矿区与保护性特定矿种。" },
   [.generalMiningZone,
    .statePlannedOrImportantValueZone,
    .protectiveSpecificMineralSpecies,
    .forbiddenMiningZoneOrPeriod]⟩

@[legal_model] def miningZoneCategoryTerms :
    LegalModel.EnumerationMapping miningZoneCategories :=
  { entries := [
      ("开采的矿产品价值", [.generalMiningZone]),
      ("国家规划矿区", [.statePlannedOrImportantValueZone]),
      ("保护性开采的特定矿种", [.protectiveSpecificMineralSpecies]),
      ("禁采区、禁采期内采矿", [.forbiddenMiningZoneOrPeriod])] }

/-- 《法释〔2016〕25号》第4条河道采砂、第5条采挖海砂与普通陆地矿产的场域模式。 -/
@[legal_model, legal_non_action] inductive MiningExtractionDomain where
  | ordinaryMineralExtraction
  | riverbedSandSinglePermitRegime
  | riverbedSandDualPermitRegime
  | seaSandExtractionDualCertRegime
  deriving DecidableEq, Repr

@[legal_model] def miningExtractionDomains :
    LegalModel (List MiningExtractionDomain) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
        "2016-12-01", 4, "1"⟩,
        "在河道管理范围内采砂，具有下列情形之一，符合刑法第三百四十三条第一款和本解释第二条、第三条规定的，以非法采矿罪定罪处罚：\n（一）依据相关规定应当办理河道采砂许可证，未取得河道采砂许可证的；\n（二）依据相关规定应当办理河道采砂许可证和采矿许可证，既未取得河道采砂许可证，又未取得采矿许可证的。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 5, "1"⟩,
          "未取得海砂开采海域使用权证，且未取得采矿许可证，采挖海砂，符合刑法第三百四十三条第一款和本解释第二条、第三条规定的，以非法采矿罪定罪处罚。"⟩,
        .relatedProvision, "未取得海砂开采海域使用权证且未取得采矿许可证采挖海砂的，以非法采矿罪定罪处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 16, "1"⟩,
          "本解释自2016年12月1日起施行。本解释施行后，《最高人民法院关于审理非法采矿、破坏性采矿刑事案件具体应用法律若干问题的解释》（法释〔2003〕9号）同时废止。"⟩,
        .relatedProvision, "《法释〔2016〕25号》自2016年12月1日起施行并废止《法释〔2003〕9号》。"⟩]
     methods := [.literal, .systematic]
     conclusion := "非法采矿涵盖一般矿产开采、河道单证制采砂、河道双证制采砂及海砂双证制（海域使用权证+采矿许可证）采挖四类行政许可场域。"
     scopeNote := "河道双证制与海砂采挖均以同时欠缺两项法定许可证书为无证构成前提。" },
   [.ordinaryMineralExtraction,
    .riverbedSandSinglePermitRegime,
    .riverbedSandDualPermitRegime,
    .seaSandExtractionDualCertRegime]⟩

@[legal_model] def miningExtractionDomainTerms :
    LegalModel.EnumerationMapping miningExtractionDomains :=
  { entries := [
      ("在河道管理范围内采砂", [.ordinaryMineralExtraction]),
      ("未取得河道采砂许可证", [.riverbedSandSinglePermitRegime]),
      ("既未取得河道采砂许可证", [.riverbedSandDualPermitRegime]),
      ("海砂开采海域使用权证", [.seaSandExtractionDualCertRegime])] }

/-- 《法释〔2016〕25号》第7条、第10条、第11条涉及的初犯修复免罚、受雇劳务免责与下游销赃分流结果。 -/
@[legal_model, legal_non_action] inductive MiningAncillaryOutcome where
  | minorCrimeNonProsecutionOrExemption
  | barredFromArt10Exemption
  | hiredLaborerExemptNotACrime
  | hiredLaborerCriminallyLiable
  | downstreamArt343JointAccomplice
  | downstreamArt312ProceedsConcealment
  | downstreamNonCrime
  deriving DecidableEq, Repr

@[legal_model] def miningAncillaryOutcomes :
    LegalModel (List MiningAncillaryOutcome) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
        "2016-12-01", 10, "1"⟩,
        "实施非法采矿犯罪，不属于“情节特别严重”，或者实施破坏性采矿犯罪，行为人系初犯，全部退赃退赔，积极修复环境，并确有悔改表现的，可以认定为犯罪情节轻微，不起诉或者免予刑事处罚。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 11, "1"⟩,
          "对受雇佣为非法采矿、破坏性采矿犯罪提供劳务的人员，除参与利润分成或者领取高额固定工资的以外，一般不以犯罪论处，但曾因非法采矿、破坏性采矿受过处罚的除外。"⟩,
        .relatedProvision, "受雇佣提供劳务人员除参与利润分成、领取高额固定工资或曾受过非法/破坏性采矿处罚外，一般不以犯罪论处。"⟩,
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 7, "1"⟩,
          "明知是犯罪所得的矿产品及其产生的收益，而予以窝藏、转移、收购、代为销售或者以其他方法掩饰、隐瞒的，依照刑法第三百一十二条的规定，以掩饰、隐瞒犯罪所得、犯罪所得收益罪定罪处罚。"⟩,
        .relatedProvision, "明知是犯罪所得的矿产品及其收益而窝藏、转移、收购、代为销售或以其他方法掩饰、隐瞒的，依刑法第312条定罪处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 7, "2"⟩,
          "实施前款规定的犯罪行为，事前通谋的，以共同犯罪论处。"⟩,
        .relatedProvision, "事前通谋的，以非法采矿或破坏性采矿共同犯罪论处。"⟩,
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 12, "1"⟩,
          "对非法采矿、破坏性采矿犯罪的违法所得及其收益，应当依法追缴或者责令退赔。"⟩,
        .relatedProvision, "违法所得及其收益依法追缴或责令退赔。"⟩,
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 12, "2"⟩,
          "对用于非法采矿、破坏性采矿犯罪的专门工具和供犯罪所用的本人财物，应当依法没收。"⟩,
        .relatedProvision, "专门工具和供犯罪所用本人财物依法没收。"⟩]
     methods := [.literal, .systematic]
     conclusion := "《法释〔2016〕25号》第7、10、11、12条分别确立初犯退赃修复免罚门禁、受雇劳务人员三项排除免责、矿产品下游事前通谋共犯对事后第312条掩隐罪分流及追缴没收规则。"
     scopeNote := "第10条明文排除非法采矿“情节特别严重”适用轻微免罚，而对破坏性采矿罪未设此排斥。" },
   [.minorCrimeNonProsecutionOrExemption,
    .barredFromArt10Exemption,
    .hiredLaborerExemptNotACrime,
    .hiredLaborerCriminallyLiable,
    .downstreamArt343JointAccomplice,
    .downstreamArt312ProceedsConcealment,
    .downstreamNonCrime]⟩

@[legal_model] def miningAncillaryOutcomeTerms :
    LegalModel.EnumerationMapping miningAncillaryOutcomes :=
  { entries := [
      ("不起诉或者免予刑事处罚", [.minorCrimeNonProsecutionOrExemption]),
      ("不属于“情节特别严重”", [.barredFromArt10Exemption]),
      ("一般不以犯罪论处", [.hiredLaborerExemptNotACrime]),
      ("参与利润分成", [.hiredLaborerCriminallyLiable]),
      ("事前通谋的，以共同犯罪", [.downstreamArt343JointAccomplice]),
      ("掩饰、隐瞒犯罪所得", [.downstreamArt312ProceedsConcealment]),
      ("明知是犯罪所得的矿产品", [.downstreamNonCrime])] }

/-- 《法释〔2016〕25号》第3、6、15条省级数额标准配置（单位：分）：
- 非法采矿一般区域入罪基准 `[10万元, 30万元]` = `[10_000_000, 30_000_000]` 分；
- 非法采矿国家规划矿区/特定矿种/禁采区禁采期入罪基准 `[5万元, 15万元]` = `[5_000_000, 15_000_000]` 分；
- 破坏性采矿一般区域破坏价值基准 `[50万元, 100万元]` = `[50_000_000, 100_000_000]` 分；
- 破坏性采矿国家规划矿区/重要价值矿区/特定矿种破坏价值基准 `[25万元, 50万元]` = `[25_000_000, 50_000_000]` 分。 -/
@[legal_model] structure MiningProvincialThresholds where
  illegalGeneralBaseFen : Nat
  illegalSpecialBaseFen : Nat
  destructiveGeneralBaseFen : Nat
  destructiveSpecialBaseFen : Nat
  deriving DecidableEq, Repr

/-- 第343条第1款非法采矿与第2款破坏性采矿案件事实（含《法释〔2016〕25号》第8条累计价值与第13、14条销赃/价格认证核定价值）。 -/
@[legal_model] structure MiningOffenceFacts where
  violatesMineralOrWaterLaw : FactStatus
  extractionDomain : MiningExtractionDomain
  unlicensedForm : Option UnlicensedMiningForm
  isSymbioticOrAssociatedMineral : FactStatus
  unauthorizedEntryIntoStateOrOthersZoneOrProtectiveSpecies : FactStatus
  lacksRiverbedSandPermit : FactStatus
  lacksSeaAreaUseRightCertificate : FactStatus
  lacksMiningLicenseForSand : FactStatus
  zoneCategory : MiningZoneCategory
  currentMineralOrDamageValueFen : Nat
  cumulativePriorUnhandledTwoYearOrUnprosecutedFen : Nat
  priorIllegalMiningAdminPenalties : Nat
  miningAdminPenaltyWindowDates : Ymd × Ymd
  severeEcologicalDamage : FactStatus
  especiallySevereEcologicalDamage : FactStatus
  severelyEndangersRiverStabilityAndFloodSafety : FactStatus
  severelyDestroysCoastline : FactStatus
  otherSeriousMiningPlot : FactStatus
  otherEspeciallySeriousMiningPlot : FactStatus
  usesDestructiveMiningMethod : FactStatus
  deriving DecidableEq, Repr

/-- 《法释〔2016〕25号》第15条联读第3条、第6条：核验各省高级法院、检察院确定的执行数额标准是否落入两高法定幅度内，并给出法定下限基准（10万/5万/50万/25万元）。 -/
@[legal_model] def validMiningProvincialThresholds :
    LegalModel (MiningProvincialThresholds → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
        "2016-12-01", 15, "1"⟩,
        "各省、自治区、直辖市高级人民法院、人民检察院，可以根据本地区实际情况，在本解释第三条、第六条规定的数额幅度内，确定本地区执行的具体数额标准，报最高人民法院、最高人民检察院备案。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 3, "1"⟩,
          "实施非法采矿行为，具有下列情形之一的，应当认定为刑法第三百四十三条第一款规定的“情节严重”：\n（一）开采的矿产品价值或者造成矿产资源破坏的价值在十万元至三十万元以上的；\n（二）在国家规划矿区、对国民经济具有重要价值的矿区采矿，开采国家规定实行保护性开采的特定矿种，或者在禁采区、禁采期内采矿，开采的矿产品价值或者造成矿产资源破坏的价值在五万元至十五万元以上的；\n（三）二年内曾因非法采矿受过两次以上行政处罚，又实施非法采矿行为的；\n（四）造成生态环境严重损害的；\n（五）其他情节严重的情形。"⟩,
        .relatedProvision, "第3条第1款确定非法采矿一般区域10万至30万元、特定区域5万至15万元幅度。"⟩,
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 6, "1"⟩,
          "造成矿产资源破坏的价值在五十万元至一百万元以上，或者造成国家规划矿区、对国民经济具有重要价值的矿区和国家规定实行保护性开采的特定矿种资源破坏的价值在二十五万元至五十万元以上的，应当认定为刑法第三百四十三条第二款规定的“造成矿产资源严重破坏”。"⟩,
        .relatedProvision, "第6条确定破坏性采矿一般区域50万至100万元、特定区域25万至50万元幅度。"⟩]
     methods := [.literal, .systematic]
     conclusion := "省级执行标准合法当且仅当四项基准分值分别处于 [10_000_000, 30_000_000]、[5_000_000, 15_000_000]、[50_000_000, 100_000_000] 与 [25_000_000, 50_000_000] 闭区间内。"
     scopeNote := "全国法定下限基准为 10万元、5万元、50万元与25万元（严格保持特定区域 2:1 减半比例）。" },
   fun t =>
     decide (10_000_000 ≤ t.illegalGeneralBaseFen ∧ t.illegalGeneralBaseFen ≤ 30_000_000 ∧
             5_000_000 ≤ t.illegalSpecialBaseFen ∧ t.illegalSpecialBaseFen ≤ 15_000_000 ∧
             50_000_000 ≤ t.destructiveGeneralBaseFen ∧ t.destructiveGeneralBaseFen ≤ 100_000_000 ∧
             25_000_000 ≤ t.destructiveSpecialBaseFen ∧ t.destructiveSpecialBaseFen ≤ 50_000_000)⟩

/-- 《法释〔2016〕25号》第2、4、5条联读刑法第343条第1款：核验行为是否构成无证擅自采矿（排除共生、伴生矿种）、擅自进入特定/他人矿区或违法河道采砂、采挖海砂前置行为要件。 -/
@[legal_model] def qualifiesIllegalMiningConductGate :
    LegalModel (MiningOffenceFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
        "2016-12-01", 2, "1"⟩,
        "具有下列情形之一的，应当认定为刑法第三百四十三条第一款规定的“未取得采矿许可证”：\n（一）无许可证的；\n（二）许可证被注销、吊销、撤销的；\n（三）超越许可证规定的矿区范围或者开采范围的；\n（四）超出许可证规定的矿种的（共生、伴生矿种除外）；\n（五）其他未取得许可证的情形。"⟩
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 343 "1"
        "违反矿产资源法的规定，未取得采矿许可证擅自采矿，擅自进入国家规划矿区、对国民经济具有重要价值的矿区和他人矿区范围采矿，或者擅自开采国家规定实行保护性开采的特定矿种，情节严重的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；情节特别严重的，处三年以上七年以下有期徒刑，并处罚金。",
        .relatedProvision, "刑法第343条第1款涵盖未取得采矿许可证擅自采矿、擅自进入国家规划/重要价值/他人矿区范围采矿及擅自开采保护性特定矿种。"⟩,
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 1, "1"⟩,
          "违反《中华人民共和国矿产资源法》《中华人民共和国水法》等法律、行政法规有关矿产资源开发、利用、保护和管理的规定的，应当认定为刑法第三百四十三条规定的“违反矿产资源法的规定”。"⟩,
        .relatedProvision, "违反矿产资源法、水法等法律法规规定构成违反矿产资源法规定。"⟩,
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 4, "1"⟩,
          "在河道管理范围内采砂，具有下列情形之一，符合刑法第三百四十三条第一款和本解释第二条、第三条规定的，以非法采矿罪定罪处罚：\n（一）依据相关规定应当办理河道采砂许可证，未取得河道采砂许可证的；\n（二）依据相关规定应当办理河道采砂许可证和采矿许可证，既未取得河道采砂许可证，又未取得采矿许可证的。"⟩,
        .relatedProvision, "河道采砂单证缺失或双证均缺失的前置许可门禁。"⟩,
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 5, "1"⟩,
          "未取得海砂开采海域使用权证，且未取得采矿许可证，采挖海砂，符合刑法第三百四十三条第一款和本解释第二条、第三条规定的，以非法采矿罪定罪处罚。"⟩,
        .relatedProvision, "采挖海砂须同时未取得海域使用权证且未取得采矿许可证。"⟩]
     methods := [.literal, .systematic]
     conclusion := "非法采矿前置行为成立须违反矿产资源法或水法等规定，且按开采场域满足：一般矿产具备非共生伴生矿豁免的无证情形或擅自进入特定/他人矿区；河道单证制无采砂证、双证制两证皆无；海砂两证皆无。"
     scopeNote := "仅超出许可证规定矿种但确属共生、伴生矿种且无其他擅自越界情形的，严格豁免无证采矿认定。" },
   fun f =>
     let domainOk : FactStatus :=
       match f.extractionDomain with
       | .ordinaryMineralExtraction =>
         let unlicOk : FactStatus :=
           match f.unlicensedForm with
           | none => .negated
           | some .exceedingLicensedMineralSpecies => f.isSymbioticOrAssociatedMineral.not
           | some _ => .established
         unlicOk.or f.unauthorizedEntryIntoStateOrOthersZoneOrProtectiveSpecies
       | .riverbedSandSinglePermitRegime =>
         f.lacksRiverbedSandPermit
       | .riverbedSandDualPermitRegime =>
         f.lacksRiverbedSandPermit.and f.lacksMiningLicenseForSand
       | .seaSandExtractionDualCertRegime =>
         f.lacksSeaAreaUseRightCertificate.and f.lacksMiningLicenseForSand
     f.violatesMineralOrWaterLaw.and domainOk⟩

/-- 第343条第1款联读《法释〔2016〕25号》第3、4(2)、5(2)、8、13、14条：非法采矿罪两档量刑核定（一般区域 `[10万, 50万)` vs 特定/禁采区域 `[5万, 25万)` 为 `0..36`月+并处或单处罚金；`5`倍即 `≥50万` / `≥25万` 升格为“情节特别严重” `36..84`月+必并罚金）。 -/
@[legal_model] def evaluateArt343Para1IllegalMining :
    LegalModel (MiningProvincialThresholds → MiningOffenceFacts → Option EnvSentenceBand) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 343 "1"
        "违反矿产资源法的规定，未取得采矿许可证擅自采矿，擅自进入国家规划矿区、对国民经济具有重要价值的矿区和他人矿区范围采矿，或者擅自开采国家规定实行保护性开采的特定矿种，情节严重的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；情节特别严重的，处三年以上七年以下有期徒刑，并处罚金。"
     supporting := [
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 3, "1"⟩,
          "实施非法采矿行为，具有下列情形之一的，应当认定为刑法第三百四十三条第一款规定的“情节严重”：\n（一）开采的矿产品价值或者造成矿产资源破坏的价值在十万元至三十万元以上的；\n（二）在国家规划矿区、对国民经济具有重要价值的矿区采矿，开采国家规定实行保护性开采的特定矿种，或者在禁采区、禁采期内采矿，开采的矿产品价值或者造成矿产资源破坏的价值在五万元至十五万元以上的；\n（三）二年内曾因非法采矿受过两次以上行政处罚，又实施非法采矿行为的；\n（四）造成生态环境严重损害的；\n（五）其他情节严重的情形。"⟩,
        .authoritativeInterpretation, "非法采矿“情节严重”五项标准（一般区域10万至30万元以上、特定/禁采区域5万至15万元以上、二年二次受罚又犯、生态环境严重损害等）。"⟩,
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 3, "2"⟩,
          "实施非法采矿行为，具有下列情形之一的，应当认定为刑法第三百四十三条第一款规定的“情节特别严重”：\n（一）数额达到前款第一项、第二项规定标准五倍以上的；\n（二）造成生态环境特别严重损害的；\n（三）其他情节特别严重的情形。"⟩,
        .authoritativeInterpretation, "非法采矿“情节特别严重”三项标准（数额达前款标准五倍以上、生态环境特别严重损害等）。"⟩,
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 4, "2"⟩,
          "实施前款规定行为，虽不具有本解释第三条第一款规定的情形，但严重影响河势稳定，危害防洪安全的，应当认定为刑法第三百四十三条第一款规定的“情节严重”。"⟩,
        .authoritativeInterpretation, "河道采砂虽未达第3条第1款数额但严重影响河势稳定、危害防洪安全的，认定为“情节严重”。"⟩,
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 5, "2"⟩,
          "实施前款规定行为，虽不具有本解释第三条第一款规定的情形，但造成海岸线严重破坏的，应当认定为刑法第三百四十三条第一款规定的“情节严重”。"⟩,
        .authoritativeInterpretation, "采挖海砂虽未达第3条第1款数额但造成海岸线严重破坏的，认定为“情节严重”。"⟩,
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 8, "1"⟩,
          "多次非法采矿、破坏性采矿构成犯罪，依法应当追诉的，或者二年内多次非法采矿、破坏性采矿未经处理的，价值数额累计计算。"⟩,
        .authoritativeInterpretation, "多次非法采矿构成犯罪依法应追诉或二年内多次未经处理的，价值数额累计计算。"⟩,
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 13, "1"⟩,
          "非法开采的矿产品价值，根据销赃数额认定；无销赃数额，销赃数额难以查证，或者根据销赃数额认定明显不合理的，根据矿产品价格和数量认定。"⟩,
        .authoritativeInterpretation, "矿产品价值依销赃数额或矿产品价格和数量认定。"⟩,
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 13, "2"⟩,
          "矿产品价值难以确定的，依据下列机构出具的报告，结合其他证据作出认定：\n（一）价格认证机构出具的报告；\n（二）省级以上人民政府国土资源、水行政、海洋等主管部门出具的报告；\n（三）国务院水行政主管部门在国家确定的重要江河、湖泊设立的流域管理机构出具的报告。"⟩,
        .authoritativeInterpretation, "价值难以确定时依价格认证机构或省级以上国土、水行政、海洋主管部门等报告认定。"⟩,
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 14, "1"⟩,
          "对案件所涉的有关专门性问题难以确定的，依据下列机构出具的鉴定意见或者报告，结合其他证据作出认定：\n（一）司法鉴定机构就生态环境损害出具的鉴定意见；\n（二）省级以上人民政府国土资源主管部门就造成矿产资源破坏的价值、是否属于破坏性开采方法出具的报告；\n（三）省级以上人民政府水行政主管部门或者国务院水行政主管部门在国家确定的重要江河、湖泊设立的流域管理机构就是否危害防洪安全出具的报告；\n（四）省级以上人民政府海洋主管部门就是否造成海岸线严重破坏出具的报告。"⟩,
        .authoritativeInterpretation, "生态环境损害、矿产破坏价值、防洪安全及海岸线破坏依专门鉴定意见或主管部门报告认定。"⟩]
     methods := [.literal, .systematic]
     conclusion := "非法采矿前置行为成立且省标合法时，累计价值达所在区域基准5倍以上或造成生态环境特别严重损害的处三年以上七年以下有期徒刑并处罚金；达1倍以上不满5倍、二年二次受罚又犯、生态严重损害、河道采砂危害防洪安全或海砂严重破坏海岸线的处三年以下有期徒刑、拘役或管制并处或单处罚金。"
     scopeNote := "传入超出第15条法定幅度的非法省级阈值时返回 none 拒绝越权裁量。" },
   fun thresh f =>
     if !validMiningProvincialThresholds.expected thresh then
       none
     else if qualifiesIllegalMiningConductGate.expected f != .established then
       none
     else
       let totalValueFen :=
         f.currentMineralOrDamageValueFen + f.cumulativePriorUnhandledTwoYearOrUnprosecutedFen
       let baseFen :=
         match f.zoneCategory with
         | .generalMiningZone => thresh.illegalGeneralBaseFen
         | .statePlannedOrImportantValueZone
         | .protectiveSpecificMineralSpecies
         | .forbiddenMiningZoneOrPeriod => thresh.illegalSpecialBaseFen
       let especiallySerious :=
         decide (5 * baseFen ≤ totalValueFen) ||
         (f.especiallySevereEcologicalDamage == .established) ||
         (f.otherEspeciallySeriousMiningPlot == .established)
       let riverFloodGate :=
         match f.extractionDomain with
         | .riverbedSandSinglePermitRegime | .riverbedSandDualPermitRegime =>
           f.severelyEndangersRiverStabilityAndFloodSafety == .established
         | _ => false
       let seaCoastGate :=
         (f.extractionDomain == .seaSandExtractionDualCertRegime) &&
         (f.severelyDestroysCoastline == .established)
       let miningWithinTwoYears :=
         match f.miningAdminPenaltyWindowDates.1.addYearsClamped? 2 with
         | none => false
         | some exp =>
           f.miningAdminPenaltyWindowDates.2.valid &&
           f.miningAdminPenaltyWindowDates.1.le f.miningAdminPenaltyWindowDates.2 &&
           f.miningAdminPenaltyWindowDates.2.le exp
       let serious :=
         decide (baseFen ≤ totalValueFen) ||
         (decide (2 ≤ f.priorIllegalMiningAdminPenalties) && miningWithinTwoYears) ||
         (f.severeEcologicalDamage == .established) ||
         riverFloodGate ||
         seaCoastGate ||
         (f.otherSeriousMiningPlot == .established)
       if especiallySerious then
         some ⟨.illegalMining343Para1, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩
       else if serious then
         some ⟨.illegalMining343Para1, .upToThreeYearsDetentionOrSurveillance, .concurrentOrStandaloneFine, false⟩
       else
         none⟩

/-- 第343条第2款联读《法释〔2016〕25号》第6、8、14条：破坏性采矿罪单档量刑核定（一般区域破坏价值 `≥ 50万元`、国家规划矿区/重要价值矿区/保护性特定矿种 `≥ 25万元`，单档 `0..60` 个月并处罚金）。 -/
@[legal_model] def evaluateArt343Para2DestructiveMining :
    LegalModel (MiningProvincialThresholds → MiningOffenceFacts → Option EnvSentenceBand) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 343 "2"
        "违反矿产资源法的规定，采取破坏性的开采方法开采矿产资源，造成矿产资源严重破坏的，处五年以下有期徒刑或者拘役，并处罚金。"
     supporting := [
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 6, "1"⟩,
          "造成矿产资源破坏的价值在五十万元至一百万元以上，或者造成国家规划矿区、对国民经济具有重要价值的矿区和国家规定实行保护性开采的特定矿种资源破坏的价值在二十五万元至五十万元以上的，应当认定为刑法第三百四十三条第二款规定的“造成矿产资源严重破坏”。"⟩,
        .authoritativeInterpretation, "造成矿产资源破坏价值在50万至100万元以上，或国家规划矿区、重要价值矿区和保护性开采特定矿种破坏价值在25万至50万元以上的，认定为“造成矿产资源严重破坏”。"⟩,
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 8, "1"⟩,
          "多次非法采矿、破坏性采矿构成犯罪，依法应当追诉的，或者二年内多次非法采矿、破坏性采矿未经处理的，价值数额累计计算。"⟩,
        .authoritativeInterpretation, "多次破坏性采矿未经处理依法累计计算价值数额。"⟩]
     methods := [.literal, .systematic]
     conclusion := "违反矿产资源法规定采取破坏性开采方法，累计造成矿产资源破坏价值达一般区域基准（基准50万元）或国家规划/重要价值矿区及保护性特定矿种减半基准（基准25万元）的，成立破坏性采矿罪，处五年以下有期徒刑或者拘役并处罚金。"
     scopeNote := "注意第6条减半范围严格对应原文列举的国家规划矿区、重要价值矿区与保护性特定矿种。" },
   fun thresh f =>
     if !validMiningProvincialThresholds.expected thresh then
       none
     else if (f.violatesMineralOrWaterLaw != .established) ||
             (f.usesDestructiveMiningMethod != .established) then
       none
     else
       let totalDamageFen :=
         f.currentMineralOrDamageValueFen + f.cumulativePriorUnhandledTwoYearOrUnprosecutedFen
       let reqFen :=
         match f.zoneCategory with
         | .statePlannedOrImportantValueZone
         | .protectiveSpecificMineralSpecies => thresh.destructiveSpecialBaseFen
         | .generalMiningZone
         | .forbiddenMiningZoneOrPeriod => thresh.destructiveGeneralBaseFen
       if decide (reqFen ≤ totalDamageFen) then
         some ⟨.destructiveMining343Para2, .upToFiveYearsOrDetention, .mandatoryConcurrentFine, false⟩
       else
         none⟩

/-- 《法释〔2016〕25号》第10条：初犯全部退赃退赔、积极修复环境并确有悔改表现的轻微免罚门禁（严格排斥非法采矿“情节特别严重”，但容许非法采矿“情节严重”与破坏性采矿罪）。 -/
@[legal_model] def evaluateFashi2016Art10MiningExemption :
    LegalModel (EnvSentenceBand → FactStatus → FactStatus → FactStatus → FactStatus → MiningAncillaryOutcome) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
        "2016-12-01", 10, "1"⟩,
        "实施非法采矿犯罪，不属于“情节特别严重”，或者实施破坏性采矿犯罪，行为人系初犯，全部退赃退赔，积极修复环境，并确有悔改表现的，可以认定为犯罪情节轻微，不起诉或者免予刑事处罚。"⟩
     methods := [.literal, .systematic]
     conclusion := "对非法采矿“情节严重”（第一档）及破坏性采矿罪（单档），若行为人系初犯、全部退赃退赔、积极修复环境且确有悔改表现，可认定犯罪情节轻微不起诉或免予刑事处罚；但非法采矿升入“情节特别严重”（36..84月档）或非采矿罪名、欠缺任一修复悔改要件的，依法排除第10条免罚。"
     scopeNote := "四个状态参数依次为：初犯、全部退赃退赔、积极修复环境、确有悔改表现。" },
   fun band firstOffender fullRestitution activeRestoration genuineRepentance =>
     let offenceEligible :=
       match band.offence with
       | .illegalMining343Para1 => band.custodial == .upToThreeYearsDetentionOrSurveillance
       | .destructiveMining343Para2 => true
       | _ => false
     let conditionsMet :=
       (firstOffender == .established) &&
       (fullRestitution == .established) &&
       (activeRestoration == .established) &&
       (genuineRepentance == .established)
     if offenceEligible && conditionsMet then
       .minorCrimeNonProsecutionOrExemption
     else
       .barredFromArt10Exemption⟩

/-- 《法释〔2016〕25号》第11条：受雇佣为非法采矿、破坏性采矿提供劳务人员的出罪安全港与三项入罪例外（参与利润分成、领取高额固定工资、曾因非法/破坏性采矿受过处罚）。 -/
@[legal_model] def evaluateFashi2016Art11HiredLaborer :
    LegalModel (FactStatus → FactStatus → FactStatus → FactStatus → MiningAncillaryOutcome) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
        "2016-12-01", 11, "1"⟩,
        "对受雇佣为非法采矿、破坏性采矿犯罪提供劳务的人员，除参与利润分成或者领取高额固定工资的以外，一般不以犯罪论处，但曾因非法采矿、破坏性采矿受过处罚的除外。"⟩
     methods := [.literal]
     conclusion := "受雇提供采矿劳务的人员，仅在既未参与利润分成、未领取高额固定工资、亦未曾因非法采矿或破坏性采矿受过处罚时享受不以犯罪论处安全港；具备任一例外即恢复刑事可罚性。"
     scopeNote := "四个状态参数依次为：系受雇提供劳务人员、参与利润分成、领取高额固定工资、曾因非法或破坏性采矿受过处罚。" },
   fun isHiredLaborer profitSharing highFixedWage priorMiningPunishment =>
     if isHiredLaborer != .established then
       .hiredLaborerCriminallyLiable
     else if (profitSharing == .established) ||
             (highFixedWage == .established) ||
             (priorMiningPunishment == .established) then
       .hiredLaborerCriminallyLiable
     else
       .hiredLaborerExemptNotACrime⟩

/-- 《法释〔2016〕25号》第7条联读刑法第312条：下游明知是犯罪所得矿产品及其收益而窝藏、转移、收购、代为销售的事前通谋共犯与事后掩饰隐瞒犯罪所得罪分流。 -/
@[legal_model] def evaluateFashi2016Art7DownstreamMineralProceeds :
    LegalModel (FactStatus → FactStatus → FactStatus → MiningAncillaryOutcome) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
        "2016-12-01", 7, "1"⟩,
        "明知是犯罪所得的矿产品及其产生的收益，而予以窝藏、转移、收购、代为销售或者以其他方法掩饰、隐瞒的，依照刑法第三百一十二条的规定，以掩饰、隐瞒犯罪所得、犯罪所得收益罪定罪处罚。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 7, "2"⟩,
          "实施前款规定的犯罪行为，事前通谋的，以共同犯罪论处。"⟩,
        .relatedProvision, "事前通谋的，以非法采矿或破坏性采矿共同犯罪论处。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 312 "1"
        "明知是犯罪所得及其产生的收益而予以窝藏、转移、收购、代为销售或者以其他方法掩饰、隐瞒的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。",
        .relatedProvision, "刑法第312条第1款掩饰、隐瞒犯罪所得、犯罪所得收益罪基本档与情节严重档。"⟩]
     methods := [.literal, .systematic]
     conclusion := "上游采矿构成犯罪且下游行为人明知系犯罪所得矿产品及其收益并实施窝藏转移收购代销等掩饰隐瞒行为时：事前通谋的成立第343条共同犯罪，无事前通谋的成立第312条掩饰、隐瞒犯罪所得、犯罪所得收益罪。"
     scopeNote := "三个状态参数依次为：上游采矿已构成犯罪并产生矿产品或收益、下游明知并实施窝藏转移收购代销等行为、存在事前通谋。" },
   fun upstreamCrime knowsAndConcealsOrAcquires priorConspiracy =>
     if (upstreamCrime != .established) || (knowsAndConcealsOrAcquires != .established) then
       .downstreamNonCrime
     else if priorConspiracy == .established then
       .downstreamArt343JointAccomplice
     else
       .downstreamArt312ProceedsConcealment⟩

/-- 定理 13：《法释〔2016〕25号》第2条第4项“共生、伴生矿种除外”法定豁免、第4条河道采砂防洪安全入罪及第5条海砂双证缺失与海岸线严重破坏入罪充要验证。 -/
theorem fashi2016Art2_symbioticMineral_exemption_and_arts4_5_riverSeaSand_gate_iff :
    let baseThresh : MiningProvincialThresholds := ⟨10_000_000, 5_000_000, 50_000_000, 25_000_000⟩
    let baseMine : MiningOffenceFacts :=
      { violatesMineralOrWaterLaw := .established, extractionDomain := .ordinaryMineralExtraction,
        unlicensedForm := some .noMiningLicense, isSymbioticOrAssociatedMineral := .negated,
        unauthorizedEntryIntoStateOrOthersZoneOrProtectiveSpecies := .negated, lacksRiverbedSandPermit := .negated,
        lacksSeaAreaUseRightCertificate := .negated, lacksMiningLicenseForSand := .negated,
        zoneCategory := .generalMiningZone, currentMineralOrDamageValueFen := 0,
        cumulativePriorUnhandledTwoYearOrUnprosecutedFen := 0, priorIllegalMiningAdminPenalties := 0,
        miningAdminPenaltyWindowDates := (⟨2024, 1, 1⟩, ⟨2024, 1, 1⟩), severeEcologicalDamage := .negated,
        especiallySevereEcologicalDamage := .negated, severelyEndangersRiverStabilityAndFloodSafety := .negated,
        severelyDestroysCoastline := .negated, otherSeriousMiningPlot := .negated,
        otherEspeciallySeriousMiningPlot := .negated, usesDestructiveMiningMethod := .negated }
    qualifiesIllegalMiningConductGate.expected
      { baseMine with unlicensedForm := some .exceedingLicensedMineralSpecies,
                       isSymbioticOrAssociatedMineral := .established } = .negated ∧
    qualifiesIllegalMiningConductGate.expected
      { baseMine with unlicensedForm := some .exceedingLicensedMineralSpecies,
                       isSymbioticOrAssociatedMineral := .negated } = .established ∧
    qualifiesIllegalMiningConductGate.expected
      { baseMine with unlicensedForm := none,
                       unauthorizedEntryIntoStateOrOthersZoneOrProtectiveSpecies := .established } = .established ∧
    qualifiesIllegalMiningConductGate.expected
      { baseMine with extractionDomain := .riverbedSandDualPermitRegime,
                       lacksRiverbedSandPermit := .established,
                       lacksMiningLicenseForSand := .negated } = .negated ∧
    evaluateArt343Para1IllegalMining.expected baseThresh
      { baseMine with extractionDomain := .riverbedSandSinglePermitRegime,
                       lacksRiverbedSandPermit := .established,
                       severelyEndangersRiverStabilityAndFloodSafety := .established } =
      some ⟨.illegalMining343Para1, .upToThreeYearsDetentionOrSurveillance, .concurrentOrStandaloneFine, false⟩ ∧
    qualifiesIllegalMiningConductGate.expected
      { baseMine with extractionDomain := .seaSandExtractionDualCertRegime,
                       lacksSeaAreaUseRightCertificate := .established,
                       lacksMiningLicenseForSand := .negated } = .negated ∧
    evaluateArt343Para1IllegalMining.expected baseThresh
      { baseMine with extractionDomain := .seaSandExtractionDualCertRegime,
                       lacksSeaAreaUseRightCertificate := .established,
                       lacksMiningLicenseForSand := .established,
                       severelyDestroysCoastline := .established } =
      some ⟨.illegalMining343Para1, .upToThreeYearsDetentionOrSurveillance, .concurrentOrStandaloneFine, false⟩ := by
  decide

/-- 定理 14：第343条第1款非法采矿罪省级幅度合法性充要判定、保护性/禁采矿区 2:1 减半（5万元 vs 10万元）与 5 倍升格（25万元 vs 50万元）全称比例不变量及 ±1 分边界定理。 -/
theorem art343Para1_illegalMining_2to1_zoneHalving_and_5x_escalation_iff :
    (∀ t : MiningProvincialThresholds,
      validMiningProvincialThresholds.expected t = true ↔
        10_000_000 ≤ t.illegalGeneralBaseFen ∧ t.illegalGeneralBaseFen ≤ 30_000_000 ∧
        5_000_000 ≤ t.illegalSpecialBaseFen ∧ t.illegalSpecialBaseFen ≤ 15_000_000 ∧
        50_000_000 ≤ t.destructiveGeneralBaseFen ∧ t.destructiveGeneralBaseFen ≤ 100_000_000 ∧
        25_000_000 ≤ t.destructiveSpecialBaseFen ∧ t.destructiveSpecialBaseFen ≤ 50_000_000) ∧
    (∀ (genBase specBase : Nat),
      genBase = 2 * specBase → 5 * genBase = 2 * (5 * specBase)) ∧
    (
     let baseThresh : MiningProvincialThresholds := ⟨10_000_000, 5_000_000, 50_000_000, 25_000_000⟩
     let baseMine : MiningOffenceFacts :=
       { violatesMineralOrWaterLaw := .established, extractionDomain := .ordinaryMineralExtraction,
         unlicensedForm := some .noMiningLicense, isSymbioticOrAssociatedMineral := .negated,
         unauthorizedEntryIntoStateOrOthersZoneOrProtectiveSpecies := .negated, lacksRiverbedSandPermit := .negated,
         lacksSeaAreaUseRightCertificate := .negated, lacksMiningLicenseForSand := .negated,
         zoneCategory := .generalMiningZone, currentMineralOrDamageValueFen := 0,
         cumulativePriorUnhandledTwoYearOrUnprosecutedFen := 0, priorIllegalMiningAdminPenalties := 0,
         miningAdminPenaltyWindowDates := (⟨2024, 1, 1⟩, ⟨2024, 1, 1⟩), severeEcologicalDamage := .negated,
         especiallySevereEcologicalDamage := .negated, severelyEndangersRiverStabilityAndFloodSafety := .negated,
         severelyDestroysCoastline := .negated, otherSeriousMiningPlot := .negated,
         otherEspeciallySeriousMiningPlot := .negated, usesDestructiveMiningMethod := .negated }
     evaluateArt343Para1IllegalMining.expected
       { baseThresh with illegalGeneralBaseFen := 9_999_999 }
       { baseMine with currentMineralOrDamageValueFen := 20_000_000 } = none ∧
     evaluateArt343Para1IllegalMining.expected
       { baseThresh with illegalGeneralBaseFen := 30_000_001 }
       { baseMine with currentMineralOrDamageValueFen := 40_000_000 } = none ∧
     evaluateArt343Para1IllegalMining.expected
       { baseThresh with illegalSpecialBaseFen := 4_999_999 }
       { baseMine with currentMineralOrDamageValueFen := 20_000_000 } = none ∧
     evaluateArt343Para1IllegalMining.expected
       { baseThresh with illegalSpecialBaseFen := 15_000_001 }
       { baseMine with currentMineralOrDamageValueFen := 20_000_000 } = none ∧
     evaluateArt343Para1IllegalMining.expected baseThresh
       { baseMine with currentMineralOrDamageValueFen := 9_999_999 } = none ∧
     evaluateArt343Para1IllegalMining.expected baseThresh
       { baseMine with currentMineralOrDamageValueFen := 10_000_000 } =
       some ⟨.illegalMining343Para1, .upToThreeYearsDetentionOrSurveillance, .concurrentOrStandaloneFine, false⟩ ∧
     evaluateArt343Para1IllegalMining.expected baseThresh
       { baseMine with currentMineralOrDamageValueFen := 30_000_000,
                        cumulativePriorUnhandledTwoYearOrUnprosecutedFen := 19_999_999 } =
       some ⟨.illegalMining343Para1, .upToThreeYearsDetentionOrSurveillance, .concurrentOrStandaloneFine, false⟩ ∧
     evaluateArt343Para1IllegalMining.expected baseThresh
       { baseMine with currentMineralOrDamageValueFen := 30_000_000,
                        cumulativePriorUnhandledTwoYearOrUnprosecutedFen := 20_000_000 } =
       some ⟨.illegalMining343Para1, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
     evaluateArt343Para1IllegalMining.expected baseThresh
       { baseMine with zoneCategory := .forbiddenMiningZoneOrPeriod,
                        currentMineralOrDamageValueFen := 4_999_999 } = none ∧
     evaluateArt343Para1IllegalMining.expected baseThresh
       { baseMine with zoneCategory := .forbiddenMiningZoneOrPeriod,
                        currentMineralOrDamageValueFen := 5_000_000 } =
       some ⟨.illegalMining343Para1, .upToThreeYearsDetentionOrSurveillance, .concurrentOrStandaloneFine, false⟩ ∧
     evaluateArt343Para1IllegalMining.expected baseThresh
       { baseMine with zoneCategory := .statePlannedOrImportantValueZone,
                        currentMineralOrDamageValueFen := 24_999_999 } =
       some ⟨.illegalMining343Para1, .upToThreeYearsDetentionOrSurveillance, .concurrentOrStandaloneFine, false⟩ ∧
     evaluateArt343Para1IllegalMining.expected baseThresh
       { baseMine with zoneCategory := .protectiveSpecificMineralSpecies,
                        currentMineralOrDamageValueFen := 25_000_000 } =
       some ⟨.illegalMining343Para1, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
     evaluateArt343Para1IllegalMining.expected baseThresh
       { baseMine with priorIllegalMiningAdminPenalties := 1,
                        miningAdminPenaltyWindowDates := (⟨2023, 8, 16⟩, ⟨2025, 8, 16⟩) } = none ∧
     evaluateArt343Para1IllegalMining.expected baseThresh
       { baseMine with priorIllegalMiningAdminPenalties := 2,
                        miningAdminPenaltyWindowDates := (⟨2023, 8, 16⟩, ⟨2025, 8, 17⟩) } = none ∧
     evaluateArt343Para1IllegalMining.expected baseThresh
       { baseMine with priorIllegalMiningAdminPenalties := 2,
                        miningAdminPenaltyWindowDates := (⟨2023, 8, 16⟩, ⟨2025, 8, 16⟩) } =
       some ⟨.illegalMining343Para1, .upToThreeYearsDetentionOrSurveillance, .concurrentOrStandaloneFine, false⟩) := by
  refine ⟨?_, ?_, ?_⟩
  · intro t
    simp [validMiningProvincialThresholds]
  · intro genBase specBase hEq
    omega
  · decide

/-- 定理 15：第343条第2款破坏性采矿罪单档重刑（一般区域 50 万元、国家规划/重要价值矿区及保护性特定矿种 25 万元，`0..60` 个月并处罚金）±1 分边界及与第343条第1款加重档（`36..84` 个月）最高刑倒挂 24 个月对比。 -/
theorem art343Para2_destructiveMining_singleTier_500k_vs_250k_and_ceilingContrast_with_art343Para1 :
    let baseThresh : MiningProvincialThresholds := ⟨10_000_000, 5_000_000, 50_000_000, 25_000_000⟩
    let baseMine : MiningOffenceFacts :=
      { violatesMineralOrWaterLaw := .established, extractionDomain := .ordinaryMineralExtraction,
        unlicensedForm := some .noMiningLicense, isSymbioticOrAssociatedMineral := .negated,
        unauthorizedEntryIntoStateOrOthersZoneOrProtectiveSpecies := .negated, lacksRiverbedSandPermit := .negated,
        lacksSeaAreaUseRightCertificate := .negated, lacksMiningLicenseForSand := .negated,
        zoneCategory := .generalMiningZone, currentMineralOrDamageValueFen := 0,
        cumulativePriorUnhandledTwoYearOrUnprosecutedFen := 0, priorIllegalMiningAdminPenalties := 0,
        miningAdminPenaltyWindowDates := (⟨2024, 1, 1⟩, ⟨2024, 1, 1⟩), severeEcologicalDamage := .negated,
        especiallySevereEcologicalDamage := .negated, severelyEndangersRiverStabilityAndFloodSafety := .negated,
        severelyDestroysCoastline := .negated, otherSeriousMiningPlot := .negated,
        otherEspeciallySeriousMiningPlot := .negated, usesDestructiveMiningMethod := .negated }
    evaluateArt343Para2DestructiveMining.expected
      { baseThresh with destructiveGeneralBaseFen := 49_999_999 }
      { baseMine with usesDestructiveMiningMethod := .established,
                       currentMineralOrDamageValueFen := 60_000_000 } = none ∧
    evaluateArt343Para2DestructiveMining.expected
      { baseThresh with destructiveGeneralBaseFen := 100_000_001 }
      { baseMine with usesDestructiveMiningMethod := .established,
                       currentMineralOrDamageValueFen := 120_000_000 } = none ∧
    evaluateArt343Para2DestructiveMining.expected
      { baseThresh with destructiveSpecialBaseFen := 24_999_999 }
      { baseMine with usesDestructiveMiningMethod := .established,
                       currentMineralOrDamageValueFen := 60_000_000 } = none ∧
    evaluateArt343Para2DestructiveMining.expected
      { baseThresh with destructiveSpecialBaseFen := 50_000_001 }
      { baseMine with usesDestructiveMiningMethod := .established,
                       currentMineralOrDamageValueFen := 60_000_000 } = none ∧
    evaluateArt343Para2DestructiveMining.expected baseThresh
      { baseMine with usesDestructiveMiningMethod := .negated,
                       currentMineralOrDamageValueFen := 80_000_000 } = none ∧
    evaluateArt343Para2DestructiveMining.expected baseThresh
      { baseMine with usesDestructiveMiningMethod := .established,
                       currentMineralOrDamageValueFen := 49_999_999 } = none ∧
    evaluateArt343Para2DestructiveMining.expected baseThresh
      { baseMine with usesDestructiveMiningMethod := .established,
                       currentMineralOrDamageValueFen := 50_000_000 } =
      some ⟨.destructiveMining343Para2, .upToFiveYearsOrDetention, .mandatoryConcurrentFine, false⟩ ∧
    evaluateArt343Para2DestructiveMining.expected baseThresh
      { baseMine with usesDestructiveMiningMethod := .established,
                       zoneCategory := .statePlannedOrImportantValueZone,
                       currentMineralOrDamageValueFen := 24_999_999 } = none ∧
    evaluateArt343Para2DestructiveMining.expected baseThresh
      { baseMine with usesDestructiveMiningMethod := .established,
                       zoneCategory := .statePlannedOrImportantValueZone,
                       currentMineralOrDamageValueFen := 25_000_000 } =
      some ⟨.destructiveMining343Para2, .upToFiveYearsOrDetention, .mandatoryConcurrentFine, false⟩ ∧
    evaluateArt343Para2DestructiveMining.expected baseThresh
      { baseMine with usesDestructiveMiningMethod := .established,
                       zoneCategory := .protectiveSpecificMineralSpecies,
                       currentMineralOrDamageValueFen := 25_000_000 } =
      some ⟨.destructiveMining343Para2, .upToFiveYearsOrDetention, .mandatoryConcurrentFine, false⟩ ∧
    (envCustodialMonthBounds.expected .upToFiveYearsOrDetention).2 + 24 =
      (envCustodialMonthBounds.expected .threeToSevenYearsFixedTerm).2 := by
  decide

/-- 定理 16：《法释〔2016〕25号》第10条初犯退赃修复免罚的法定非对称性：在同样 50 万元（`50_000_000` 分）损害数额下，非法采矿因触及“情节特别严重”（`36..84`月）被法定排除免罚，而破坏性采矿罪（`0..60`月）及非法采矿“情节严重”（`< 50万元`）符合四要件时均可免予刑事处罚。 -/
theorem fashi2016Art10_restorationExemption_bars_especiallySeriousIllegalMining_but_allows_destructiveMining :
    (∀ (band : EnvSentenceBand) (first restit restore repent : FactStatus),
      evaluateFashi2016Art10MiningExemption.expected band first restit restore repent =
        .minorCrimeNonProsecutionOrExemption ↔
        ((band.offence = .illegalMining343Para1 ∧
          band.custodial = .upToThreeYearsDetentionOrSurveillance) ∨
         band.offence = .destructiveMining343Para2) ∧
        first = .established ∧
        restit = .established ∧
        restore = .established ∧
        repent = .established) ∧
    evaluateFashi2016Art10MiningExemption.expected
      ⟨.illegalMining343Para1, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩
      .established .established .established .established = .barredFromArt10Exemption ∧
    evaluateFashi2016Art10MiningExemption.expected
      ⟨.illegalMining343Para1, .upToThreeYearsDetentionOrSurveillance, .concurrentOrStandaloneFine, false⟩
      .established .established .established .established = .minorCrimeNonProsecutionOrExemption ∧
    evaluateFashi2016Art10MiningExemption.expected
      ⟨.destructiveMining343Para2, .upToFiveYearsOrDetention, .mandatoryConcurrentFine, false⟩
      .established .established .established .established = .minorCrimeNonProsecutionOrExemption := by
  refine ⟨?_, by decide, by decide, by decide⟩
  intro band first restit restore repent
  dsimp only [evaluateFashi2016Art10MiningExemption]
  rcases band with ⟨off, cust, prop, hvr⟩
  cases off <;>
    simp [Bool.and_eq_true, beq_iff_eq, and_assoc]

/-- 定理 17：《法释〔2016〕25号》第11条受雇提供劳务人员不作为犯罪安全港及利润分成、高额固定工资、采矿处罚前科三项排除事由全称充要刻画。 -/
theorem fashi2016Art11_hiredLaborer_safeHarbor_and_threeExceptions_iff :
    ∀ (hired profit highWage prior : FactStatus),
      evaluateFashi2016Art11HiredLaborer.expected hired profit highWage prior =
        .hiredLaborerExemptNotACrime ↔
        hired = .established ∧
        profit ≠ .established ∧
        highWage ≠ .established ∧
        prior ≠ .established := by
  intro hired profit highWage prior
  cases hired <;> cases profit <;> cases highWage <;> cases prior <;> decide

/-- 定理 18：《法释〔2016〕25号》第7条矿产品下游窝藏转移收购代销的事前通谋共犯（第343条）与事后掩饰隐瞒犯罪所得罪（第312条）精确分流充要刻画。 -/
theorem fashi2016Art7_downstreamMineralProceeds_priorConspiracy_vs_art312_split_iff :
    ∀ (upstream knows conspire : FactStatus),
      (evaluateFashi2016Art7DownstreamMineralProceeds.expected upstream knows conspire =
        .downstreamArt343JointAccomplice ↔
        upstream = .established ∧ knows = .established ∧ conspire = .established) ∧
      (evaluateFashi2016Art7DownstreamMineralProceeds.expected upstream knows conspire =
        .downstreamArt312ProceedsConcealment ↔
        upstream = .established ∧ knows = .established ∧ conspire ≠ .established) ∧
      (evaluateFashi2016Art7DownstreamMineralProceeds.expected upstream knows conspire =
        .downstreamNonCrime ↔
        upstream ≠ .established ∨ knows ≠ .established) := by
  intro upstream knows conspire
  cases upstream <;> cases knows <;> cases conspire <;> decide

/-! ## 五、野生动物三轨保护、农用地对自然保护地及国家重点保护植物与盗伐滥伐林木谱系（第341、342、342之一、344、345条） -/

/-- 第341条野生动物刑事保护三轨对象与行为类别。 -/
@[legal_model, legal_non_action] inductive WildlifeProtectionTrack where
  | stateKeyProtectedPreciousEndangered341Para1
  | forbiddenHuntingZonePeriodOrTool341Para2
  | wildNaturallyGrowingTerrestrialOutsidePara1_341Para3
  deriving DecidableEq, Repr

@[legal_model] def wildlifeProtectionTracks :
    LegalModel (List WildlifeProtectionTrack) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 341 "1"
        "非法猎捕、杀害国家重点保护的珍贵、濒危野生动物的，或者非法收购、运输、出售国家重点保护的珍贵、濒危野生动物及其制品的，处五年以下有期徒刑或者拘役，并处罚金；情节严重的，处五年以上十年以下有期徒刑，并处罚金；情节特别严重的，处十年以上有期徒刑，并处罚金或者没收财产。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 341 "2"
        "违反狩猎法规，在禁猎区、禁猎期或者使用禁用的工具、方法进行狩猎，破坏野生动物资源，情节严重的，处三年以下有期徒刑、拘役、管制或者罚金。",
        .relatedProvision, "第341条第2款：违反狩猎法规在禁猎区、禁猎期或使用禁用工具、方法狩猎破坏野生动物资源。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 341 "3"
        "违反野生动物保护管理法规，以食用为目的非法猎捕、收购、运输、出售第一款规定以外的在野外环境自然生长繁殖的陆生野生动物，情节严重的，依照前款的规定处罚。",
        .relatedProvision, "《刑法修正案（十一）》新增第341条第3款：以食用为目的非法猎捕、收购、运输、出售第一款规定以外在野外环境自然生长繁殖的陆生野生动物。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第341条按保护级别与行为目的构建国家重点保护珍贵濒危野生动物、非法狩猎、以及以食用为目的野外自然生长繁殖普通陆生野生动物三轨规范。"
     scopeNote := "第3款严格排除人工繁育非野外自然生长繁殖种群及非食用目的行为。" },
   [.stateKeyProtectedPreciousEndangered341Para1,
    .forbiddenHuntingZonePeriodOrTool341Para2,
    .wildNaturallyGrowingTerrestrialOutsidePara1_341Para3]⟩

@[legal_model] def wildlifeProtectionTrackTerms :
    LegalModel.EnumerationMapping wildlifeProtectionTracks :=
  { entries := [
      ("珍贵、濒危野生动物的", [.stateKeyProtectedPreciousEndangered341Para1]),
      ("禁猎区、禁猎期", [.forbiddenHuntingZonePeriodOrTool341Para2]),
      ("在野外环境自然生长繁殖", [.wildNaturallyGrowingTerrestrialOutsidePara1_341Para3])] }

/-- 第342条之一破坏自然保护地罪与第345条第4款林木从重处罚涉及的自然保护地层级。 -/
@[legal_model, legal_non_action] inductive ProtectedNaturalAreaLevel where
  | nationalPark
  | nationalLevelNatureReserve
  | localOrOtherAreaOutsideNationalParkAndReserve
  deriving DecidableEq, Repr

@[legal_model] def protectedNaturalAreaLevels :
    LegalModel (List ProtectedNaturalAreaLevel) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 342 1) "1"
        "违反自然保护地管理法规，在国家公园、国家级自然保护区进行开垦、开发活动或者修建建筑物，造成严重后果或者有其他恶劣情节的，处五年以下有期徒刑或者拘役，并处或者单处罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 345 "4"
        "盗伐、滥伐国家级自然保护区内的森林或者其他林木的，从重处罚。",
        .relatedProvision, "第345条第4款：盗伐、滥伐国家级自然保护区内的森林或者其他林木的，从重处罚。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 342 "1"
        "违反土地管理法规，非法占用耕地、林地等农用地，改变被占用土地用途，数量较大，造成耕地、林地等农用地大量毁坏的，处五年以下有期徒刑或者拘役，并处或者单处罚金。",
        .relatedProvision, "国家公园与国家级自然保护区以外非法占用耕地、林地等农用地改变用途大量毁坏的，适用第342条。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第342条之一严格限定于国家公园与国家级自然保护区两类最高层级自然保护地，第345条第4款法定从重则精确锚定国家级自然保护区。"
     scopeNote := "地方级自然保护区不满足第342条之一的场域构成要件，若非法占用林地农用地大量毁坏依第342条论处。" },
   [.nationalPark,
    .nationalLevelNatureReserve,
    .localOrOtherAreaOutsideNationalParkAndReserve]⟩

@[legal_model] def protectedNaturalAreaLevelTerms :
    LegalModel.EnumerationMapping protectedNaturalAreaLevels :=
  { entries := [
      ("国家公园", [.nationalPark]),
      ("国家级自然保护区", [.nationalLevelNatureReserve]),
      ("耕地、林地等农用地", [.localOrOtherAreaOutsideNationalParkAndReserve])] }

/-- 第345条森林与林木犯罪的三类行为模式：盗伐林木（第1款）、滥伐林木（第2款）、非法收购运输明知是盗伐滥伐的林木（第3款）。 -/
@[legal_model, legal_non_action] inductive ForestTimberMode where
  | theftOfTrees345Para1
  | abusiveLogging345Para2
  | acquiringTransportingIllegalTimber345Para3
  deriving DecidableEq, Repr

@[legal_model] def forestTimberModes :
    LegalModel (List ForestTimberMode) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 345 "1"
        "盗伐森林或者其他林木，数量较大的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；数量巨大的，处三年以上七年以下有期徒刑，并处罚金；数量特别巨大的，处七年以上有期徒刑，并处罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 345 "2"
        "违反森林法的规定，滥伐森林或者其他林木，数量较大的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；数量巨大的，处三年以上七年以下有期徒刑，并处罚金。",
        .relatedProvision, "第345条第2款：违反森林法的规定，滥伐森林或者其他林木。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 345 "3"
        "非法收购、运输明知是盗伐、滥伐的林木，情节严重的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；情节特别严重的，处三年以上七年以下有期徒刑，并处罚金。",
        .relatedProvision, "第345条第3款：非法收购、运输明知是盗伐、滥伐的林木。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第345条前3款分别规制无权占有型盗伐林木、违反森林法超证无证型滥伐林木及下游明知型非法收购运输盗伐滥伐林木。"
     scopeNote := "盗伐林木设三档（最高七年以上至十五年），滥伐林木与下游收购运输均仅设两档（最高封顶七年）。" },
   [.theftOfTrees345Para1,
    .abusiveLogging345Para2,
    .acquiringTransportingIllegalTimber345Para3]⟩

@[legal_model] def forestTimberModeTerms :
    LegalModel.EnumerationMapping forestTimberModes :=
  { entries := [
      ("盗伐森林或者其他林木", [.theftOfTrees345Para1]),
      ("滥伐森林或者其他林木", [.abusiveLogging345Para2]),
      ("非法收购、运输明知是", [.acquiringTransportingIllegalTimber345Para3])] }

/-- 第345条林木数量/情节四阶梯：未达入罪标准、数量较大/情节严重、数量巨大/情节特别严重、数量特别巨大。 -/
@[legal_model, legal_non_action] inductive TimberScaleTier where
  | belowCriminalThreshold
  | largeOrSerious
  | hugeOrEspeciallySerious
  | especiallyHuge
  deriving DecidableEq, Repr

@[legal_model] def timberScaleTiers :
    LegalModel (List TimberScaleTier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 345 "1"
        "盗伐森林或者其他林木，数量较大的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；数量巨大的，处三年以上七年以下有期徒刑，并处罚金；数量特别巨大的，处七年以上有期徒刑，并处罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 345 "3"
        "非法收购、运输明知是盗伐、滥伐的林木，情节严重的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；情节特别严重的，处三年以上七年以下有期徒刑，并处罚金。",
        .relatedProvision, "第345条第3款以“情节严重”与“情节特别严重”对应三年以下与三至七年两档。"⟩]
     methods := [.literal, .systematic]
     conclusion := "林木犯罪按数量较大（或情节严重）、数量巨大（或情节特别严重）及盗伐专属的数量特别巨大分层。"
     scopeNote := "未达数量较大或情节严重标准的不构成第345条犯罪。" },
   [.belowCriminalThreshold,
    .largeOrSerious,
    .hugeOrEspeciallySerious,
    .especiallyHuge]⟩

@[legal_model] def timberScaleTierTerms :
    LegalModel.EnumerationMapping timberScaleTiers :=
  { entries := [
      ("森林或者其他林木", [.belowCriminalThreshold]),
      ("数量较大的", [.largeOrSerious]),
      ("数量巨大的", [.hugeOrEspeciallySerious]),
      ("数量特别巨大的", [.especiallyHuge])] }

/-- 第341条三款野生动物犯罪事实结构。 -/
@[legal_model] structure WildlifeOffenceFacts where
  track : WildlifeProtectionTrack
  illegalActCommitted : FactStatus
  forFoodConsumptionPurpose : FactStatus
  naturallyGrowingAndBreedingInWild : FactStatus
  destroysWildlifeResources : FactStatus
  seriousCircumstances : FactStatus
  especiallySeriousCircumstances : FactStatus
  deriving DecidableEq, Repr

/-- 第342条非法占用农用地罪与第342条之一破坏自然保护地罪（含择一重竞合）事实结构。 -/
@[legal_model] structure LandAndProtectedAreaFacts where
  violatesLandManagementRegs : FactStatus
  illegallyOccupiesAgriOrForestLand : FactStatus
  changesOccupiedLandUse : FactStatus
  largeQuantityMassiveDestruction : FactStatus
  violatesProtectedAreaRegs : FactStatus
  areaLevel : ProtectedNaturalAreaLevel
  reclamationDevelopmentOrBuilding : FactStatus
  causesSeriousConsequenceOrEgregiousPlot : FactStatus
  concurrentHeavierCrimeBand : Option EnvSentenceBand
  deriving DecidableEq, Repr

/-- 第344条危害国家重点保护植物罪与第345条盗伐、滥伐、非法收购运输林木罪事实结构。 -/
@[legal_model] structure PlantAndForestFacts where
  targetsStateKeyProtectedPlant344 : FactStatus
  violatesStateOrForestLaw : FactStatus
  illegalPlantOrLoggingAct : FactStatus
  timberMode : ForestTimberMode
  knowsTimberStolenOrAbusivelyLogged : FactStatus
  scaleTier : TimberScaleTier
  inNationalLevelNatureReserve : FactStatus
  deriving DecidableEq, Repr

/-- 第341条第1、2、3款野生动物三轨定罪量刑核验：
第1款珍贵濒危野生动物无需“情节严重”即可入基本档（`0..60`月+必并罚金），并可升至 `60..120`月与 `120..180`月+罚金或没收财产；
第2款非法狩猎须破坏野生动物资源且“情节严重”（`0..36`月或单处罚金）；
第3款《刑法修正案（十一）》陆生野生动物须同时满足“第一款以外野外自然生长繁殖”、“以食用为目的”且“情节严重”，依照第2款封顶于 `0..36`月或单处罚金。 -/
@[legal_model] def evaluateArt341Wildlife :
    LegalModel (WildlifeOffenceFacts → Option EnvSentenceBand) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 341 "3"
        "违反野生动物保护管理法规，以食用为目的非法猎捕、收购、运输、出售第一款规定以外的在野外环境自然生长繁殖的陆生野生动物，情节严重的，依照前款的规定处罚。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 341 "1"
        "非法猎捕、杀害国家重点保护的珍贵、濒危野生动物的，或者非法收购、运输、出售国家重点保护的珍贵、濒危野生动物及其制品的，处五年以下有期徒刑或者拘役，并处罚金；情节严重的，处五年以上十年以下有期徒刑，并处罚金；情节特别严重的，处十年以上有期徒刑，并处罚金或者没收财产。",
        .relatedProvision, "第341条第1款珍贵、濒危野生动物三档重刑（五年以下、五至十年、十年以上并处罚金或没收财产）。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 341 "2"
        "违反狩猎法规，在禁猎区、禁猎期或者使用禁用的工具、方法进行狩猎，破坏野生动物资源，情节严重的，处三年以下有期徒刑、拘役、管制或者罚金。",
        .relatedProvision, "第341条第2款非法狩猎罪情节严重的处三年以下有期徒刑、拘役、管制或者罚金。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第341条第1款行为即入罪且设三档重刑，第2款与第3款均以“情节严重”为入罪门槛且法定最高刑封顶于36个月；第3款额外严格受“以食用为目的”与“野外环境自然生长繁殖”双重限制。"
     scopeNote := "国家重点保护野生动物即使以食用为目的亦优先适用第341条第1款重刑，不降格适用第3款。" },
   fun f =>
     if f.illegalActCommitted != .established then
       none
     else
       match f.track with
       | .stateKeyProtectedPreciousEndangered341Para1 =>
         if f.especiallySeriousCircumstances == .established then
           some ⟨.endangeredWildlife341Para1, .tenYearsOrMoreFixedTerm, .mandatoryFineOrConfiscation, false⟩
         else if f.seriousCircumstances == .established then
           some ⟨.endangeredWildlife341Para1, .fiveToTenYearsFixedTerm, .mandatoryConcurrentFine, false⟩
         else
           some ⟨.endangeredWildlife341Para1, .upToFiveYearsOrDetention, .mandatoryConcurrentFine, false⟩
       | .forbiddenHuntingZonePeriodOrTool341Para2 =>
         if (f.destroysWildlifeResources == .established) && (f.seriousCircumstances == .established) then
           some ⟨.illegalHunting341Para2, .upToThreeYearsDetentionOrSurveillance, .principalOrStandaloneFine, false⟩
         else
           none
       | .wildNaturallyGrowingTerrestrialOutsidePara1_341Para3 =>
         if (f.forFoodConsumptionPurpose == .established) &&
            (f.naturallyGrowingAndBreedingInWild == .established) &&
            (f.seriousCircumstances == .established) then
           some ⟨.edibleWildTerrestrialWildlife341Para3, .upToThreeYearsDetentionOrSurveillance, .principalOrStandaloneFine, false⟩
         else
           none⟩

/-- 第342条非法占用农用地罪与《刑法修正案（十一）》第342条之一破坏自然保护地罪（含第2款择一重竞合）裁决模型。 -/
@[legal_model] def evaluateArt342And342_1LandAndProtectedArea :
    LegalModel (LandAndProtectedAreaFacts → Option EnvSentenceBand) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 342 1) "1"
        "违反自然保护地管理法规，在国家公园、国家级自然保护区进行开垦、开发活动或者修建建筑物，造成严重后果或者有其他恶劣情节的，处五年以下有期徒刑或者拘役，并处或者单处罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 342 1) "2"
        "有前款行为，同时构成其他犯罪的，依照处罚较重的规定定罪处罚。",
        .relatedProvision, "第342条之一第2款：有前款行为，同时构成其他犯罪的，依照处罚较重的规定定罪处罚。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 342 "1"
        "违反土地管理法规，非法占用耕地、林地等农用地，改变被占用土地用途，数量较大，造成耕地、林地等农用地大量毁坏的，处五年以下有期徒刑或者拘役，并处或者单处罚金。",
        .relatedProvision, "第342条：违反土地管理法规非法占用耕地、林地等农用地，改变被占用土地用途，数量较大，造成大量毁坏的，处五年以下有期徒刑或者拘役，并处或者单处罚金。"⟩]
     methods := [.literal, .systematic]
     conclusion := "在国家公园或国家级自然保护区违法开垦开发或修建建筑物造成严重后果或有其他恶劣情节的成立第342条之一（0..60月+并处或单处罚金），若同时构成法定最高刑高于60个月的其他犯罪则依第2款择重处；不成立第342条之一但非法占用农用地改变用途数量较大造成大量毁坏的成立第342条。"
     scopeNote := "地方级自然保护区不触发第342条之一；未改变被占用土地用途的不触发第342条。" },
   fun f =>
     let inNationalProtectedArea :=
       (f.areaLevel == .nationalPark) || (f.areaLevel == .nationalLevelNatureReserve)
     let qualifies342_1 :=
       (f.violatesProtectedAreaRegs == .established) &&
       inNationalProtectedArea &&
       (f.reclamationDevelopmentOrBuilding == .established) &&
       (f.causesSeriousConsequenceOrEgregiousPlot == .established)
     let qualifies342 :=
       (f.violatesLandManagementRegs == .established) &&
       (f.illegallyOccupiesAgriOrForestLand == .established) &&
       (f.changesOccupiedLandUse == .established) &&
       (f.largeQuantityMassiveDestruction == .established)
     if qualifies342_1 then
       match f.concurrentHeavierCrimeBand with
       | some other =>
         if decide (60 < (envCustodialMonthBounds.expected other.custodial).2) then
           some other
         else
           some ⟨.sabotagingProtectedNaturalArea342_1, .upToFiveYearsOrDetention, .concurrentOrStandaloneFine, false⟩
       | none =>
         some ⟨.sabotagingProtectedNaturalArea342_1, .upToFiveYearsOrDetention, .concurrentOrStandaloneFine, false⟩
     else if qualifies342 then
       some ⟨.illegalOccupationAgriLand342, .upToFiveYearsOrDetention, .concurrentOrStandaloneFine, false⟩
     else
       none⟩

/-- 第344条危害国家重点保护植物罪与第345条第1至4款盗伐林木、滥伐林木、非法收购运输盗伐滥伐林木及国家级自然保护区法定从重核验。 -/
@[legal_model] def evaluateArt344And345PlantsAndForests :
    LegalModel (PlantAndForestFacts → Option EnvSentenceBand) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 345 "1"
        "盗伐森林或者其他林木，数量较大的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；数量巨大的，处三年以上七年以下有期徒刑，并处罚金；数量特别巨大的，处七年以上有期徒刑，并处罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 344 "1"
        "违反国家规定，非法采伐、毁坏珍贵树木或者国家重点保护的其他植物的，或者非法收购、运输、加工、出售珍贵树木或者国家重点保护的其他植物及其制品的，处三年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金。",
        .relatedProvision, "第344条危害国家重点保护植物罪：基本档三年以下并处罚金，情节严重档三至七年并处罚金。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 345 "2"
        "违反森林法的规定，滥伐森林或者其他林木，数量较大的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；数量巨大的，处三年以上七年以下有期徒刑，并处罚金。",
        .relatedProvision, "第345条第2款滥伐林木罪：数量较大三年以下并处或单处罚金，数量巨大三至七年并处罚金（无七年以上第三档）。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 345 "3"
        "非法收购、运输明知是盗伐、滥伐的林木，情节严重的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；情节特别严重的，处三年以上七年以下有期徒刑，并处罚金。",
        .relatedProvision, "第345条第3款非法收购、运输明知是盗伐、滥伐的林木罪：情节严重三年以下，情节特别严重三至七年。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 345 "4"
        "盗伐、滥伐国家级自然保护区内的森林或者其他林木的，从重处罚。",
        .relatedProvision, "第345条第4款：盗伐、滥伐国家级自然保护区内的森林或者其他林木的，从重处罚。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第344条行为即入罪且两档均必并处罚金；第345条盗伐林木设三档（最高84..180月），滥伐林木封顶于第二档（36..84月），非法收购运输严格以“明知”为要件且封顶于第二档（36..84月）；盗伐、滥伐国家级自然保护区内林木的触发第345条第4款法定从重。"
     scopeNote := "第345条第4款明文针对“盗伐、滥伐”，单纯事后收购运输行为不直接适用第4款。" },
   fun f =>
     if f.illegalPlantOrLoggingAct != .established then
       none
     else if f.targetsStateKeyProtectedPlant344 == .established then
       if f.violatesStateOrForestLaw != .established then
         none
       else
         match f.scaleTier with
         | .hugeOrEspeciallySerious | .especiallyHuge =>
           some ⟨.stateKeyProtectedPlants344, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩
         | .belowCriminalThreshold | .largeOrSerious =>
           some ⟨.stateKeyProtectedPlants344, .upToThreeYearsDetentionOrSurveillance, .mandatoryConcurrentFine, false⟩
     else
       let reserveHeavier := f.inNationalLevelNatureReserve == .established
       match f.timberMode with
       | .theftOfTrees345Para1 =>
         match f.scaleTier with
         | .belowCriminalThreshold => none
         | .largeOrSerious =>
           some ⟨.theftOfTrees345Para1, .upToThreeYearsDetentionOrSurveillance, .concurrentOrStandaloneFine, reserveHeavier⟩
         | .hugeOrEspeciallySerious =>
           some ⟨.theftOfTrees345Para1, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, reserveHeavier⟩
         | .especiallyHuge =>
           some ⟨.theftOfTrees345Para1, .sevenYearsOrMoreFixedTerm, .mandatoryConcurrentFine, reserveHeavier⟩
       | .abusiveLogging345Para2 =>
         if f.violatesStateOrForestLaw != .established then
           none
         else
           match f.scaleTier with
           | .belowCriminalThreshold => none
           | .largeOrSerious =>
             some ⟨.abusiveLogging345Para2, .upToThreeYearsDetentionOrSurveillance, .concurrentOrStandaloneFine, reserveHeavier⟩
           | .hugeOrEspeciallySerious | .especiallyHuge =>
             some ⟨.abusiveLogging345Para2, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, reserveHeavier⟩
       | .acquiringTransportingIllegalTimber345Para3 =>
         if f.knowsTimberStolenOrAbusivelyLogged != .established then
           none
         else
           match f.scaleTier with
           | .belowCriminalThreshold => none
           | .largeOrSerious =>
             some ⟨.acquiringTransportingIllegalTimber345Para3, .upToThreeYearsDetentionOrSurveillance, .concurrentOrStandaloneFine, false⟩
           | .hugeOrEspeciallySerious | .especiallyHuge =>
             some ⟨.acquiringTransportingIllegalTimber345Para3, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩⟩

/-- 定理 19：第341条第1款珍贵濒危野生动物三档重刑（最高 180 个月+没收财产）与《刑法修正案（十一）》第341条第3款“以食用为目的”野外陆生野生动物罪单档 36 个月上限（相差 144 个月）及非食用/人工繁育出罪边界。 -/
theorem art341_endangeredWildlife_threeTier_vs_amendmentXI_edibleTerrestrial_36MonthCap_asymmetry :
    (∀ f : WildlifeOffenceFacts,
      evaluateArt341Wildlife.expected f =
        some ⟨.edibleWildTerrestrialWildlife341Para3, .upToThreeYearsDetentionOrSurveillance, .principalOrStandaloneFine, false⟩ ↔
        f.illegalActCommitted = .established ∧
        f.track = .wildNaturallyGrowingTerrestrialOutsidePara1_341Para3 ∧
        f.forFoodConsumptionPurpose = .established ∧
        f.naturallyGrowingAndBreedingInWild = .established ∧
        f.seriousCircumstances = .established) ∧
    evaluateArt341Wildlife.expected
      ⟨.stateKeyProtectedPreciousEndangered341Para1, .established, .negated, .negated, .negated, .negated, .negated⟩ =
      some ⟨.endangeredWildlife341Para1, .upToFiveYearsOrDetention, .mandatoryConcurrentFine, false⟩ ∧
    evaluateArt341Wildlife.expected
      ⟨.stateKeyProtectedPreciousEndangered341Para1, .established, .negated, .negated, .negated, .established, .negated⟩ =
      some ⟨.endangeredWildlife341Para1, .fiveToTenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    evaluateArt341Wildlife.expected
      ⟨.stateKeyProtectedPreciousEndangered341Para1, .established, .negated, .negated, .negated, .established, .established⟩ =
      some ⟨.endangeredWildlife341Para1, .tenYearsOrMoreFixedTerm, .mandatoryFineOrConfiscation, false⟩ ∧
    evaluateArt341Wildlife.expected
      ⟨.forbiddenHuntingZonePeriodOrTool341Para2, .established, .negated, .negated, .established, .negated, .negated⟩ = none ∧
    evaluateArt341Wildlife.expected
      ⟨.forbiddenHuntingZonePeriodOrTool341Para2, .established, .negated, .negated, .established, .established, .negated⟩ =
      some ⟨.illegalHunting341Para2, .upToThreeYearsDetentionOrSurveillance, .principalOrStandaloneFine, false⟩ ∧
    evaluateArt341Wildlife.expected
      ⟨.wildNaturallyGrowingTerrestrialOutsidePara1_341Para3, .established, .negated, .established, .established, .established, .established⟩ = none ∧
    evaluateArt341Wildlife.expected
      ⟨.wildNaturallyGrowingTerrestrialOutsidePara1_341Para3, .established, .established, .negated, .established, .established, .established⟩ = none ∧
    (envCustodialMonthBounds.expected .upToThreeYearsDetentionOrSurveillance).2 + 144 =
      (envCustodialMonthBounds.expected .tenYearsOrMoreFixedTerm).2 := by
  refine ⟨?_, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩
  intro f
  rcases f with ⟨trk, act, food, wild, dest, ser, esp⟩
  cases trk <;> cases act <;> cases food <;> cases wild <;> cases dest <;> cases ser <;> cases esp <;> decide

/-- 定理 20：第342条非法占用农用地“改变被占用土地用途”门禁对《刑法修正案（十一）》第342条之一“国家公园、国家级自然保护区”场域门禁及重罪竞合择一重定理。 -/
theorem art342_landUseChange_vs_art342_1_nationalParkReserve_venueGate_and_heavierConcurrence_iff :
    evaluateArt342And342_1LandAndProtectedArea.expected
      ⟨.established, .established, .negated, .established, .negated, .localOrOtherAreaOutsideNationalParkAndReserve, .negated, .negated, none⟩ = none ∧
    evaluateArt342And342_1LandAndProtectedArea.expected
      ⟨.established, .established, .established, .established, .negated, .localOrOtherAreaOutsideNationalParkAndReserve, .negated, .negated, none⟩ =
      some ⟨.illegalOccupationAgriLand342, .upToFiveYearsOrDetention, .concurrentOrStandaloneFine, false⟩ ∧
    evaluateArt342And342_1LandAndProtectedArea.expected
      ⟨.negated, .negated, .negated, .negated, .established, .localOrOtherAreaOutsideNationalParkAndReserve, .established, .established, none⟩ = none ∧
    evaluateArt342And342_1LandAndProtectedArea.expected
      ⟨.negated, .negated, .negated, .negated, .established, .nationalPark, .established, .established, none⟩ =
      some ⟨.sabotagingProtectedNaturalArea342_1, .upToFiveYearsOrDetention, .concurrentOrStandaloneFine, false⟩ ∧
    evaluateArt342And342_1LandAndProtectedArea.expected
      ⟨.negated, .negated, .negated, .negated, .established, .nationalLevelNatureReserve, .established, .established,
       some ⟨.destructiveMining343Para2, .upToFiveYearsOrDetention, .mandatoryConcurrentFine, false⟩⟩ =
      some ⟨.sabotagingProtectedNaturalArea342_1, .upToFiveYearsOrDetention, .concurrentOrStandaloneFine, false⟩ ∧
    evaluateArt342And342_1LandAndProtectedArea.expected
      ⟨.negated, .negated, .negated, .negated, .established, .nationalLevelNatureReserve, .established, .established,
       some ⟨.environmentalPollution338, .sevenYearsOrMoreFixedTerm, .mandatoryConcurrentFine, false⟩⟩ =
      some ⟨.environmentalPollution338, .sevenYearsOrMoreFixedTerm, .mandatoryConcurrentFine, false⟩ := by
  decide

/-- 定理 21：第344条危害国家重点保护植物罪必并罚金、第345条第1款盗伐林木三档（最高 180 个月）与第345条第2款滥伐林木两档封顶（最高 84 个月，相差 96 个月）及第345条第3款“明知”门禁非对称定理。 -/
theorem art344_mandatoryFine_vs_art345_theft180MonthCeiling_and_abusiveLogging84MonthCap_asymmetry :
    evaluateArt344And345PlantsAndForests.expected
      ⟨.established, .established, .established, .theftOfTrees345Para1, .negated, .belowCriminalThreshold, .negated⟩ =
      some ⟨.stateKeyProtectedPlants344, .upToThreeYearsDetentionOrSurveillance, .mandatoryConcurrentFine, false⟩ ∧
    evaluateArt344And345PlantsAndForests.expected
      ⟨.established, .established, .established, .theftOfTrees345Para1, .negated, .hugeOrEspeciallySerious, .negated⟩ =
      some ⟨.stateKeyProtectedPlants344, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    evaluateArt344And345PlantsAndForests.expected
      ⟨.established, .negated, .established, .theftOfTrees345Para1, .negated, .largeOrSerious, .negated⟩ = none ∧
    evaluateArt344And345PlantsAndForests.expected
      ⟨.negated, .negated, .established, .theftOfTrees345Para1, .negated, .belowCriminalThreshold, .negated⟩ = none ∧
    evaluateArt344And345PlantsAndForests.expected
      ⟨.negated, .negated, .established, .theftOfTrees345Para1, .negated, .largeOrSerious, .negated⟩ =
      some ⟨.theftOfTrees345Para1, .upToThreeYearsDetentionOrSurveillance, .concurrentOrStandaloneFine, false⟩ ∧
    evaluateArt344And345PlantsAndForests.expected
      ⟨.negated, .negated, .established, .theftOfTrees345Para1, .negated, .hugeOrEspeciallySerious, .negated⟩ =
      some ⟨.theftOfTrees345Para1, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    evaluateArt344And345PlantsAndForests.expected
      ⟨.negated, .negated, .established, .theftOfTrees345Para1, .negated, .especiallyHuge, .negated⟩ =
      some ⟨.theftOfTrees345Para1, .sevenYearsOrMoreFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    evaluateArt344And345PlantsAndForests.expected
      ⟨.negated, .negated, .established, .abusiveLogging345Para2, .negated, .especiallyHuge, .negated⟩ = none ∧
    evaluateArt344And345PlantsAndForests.expected
      ⟨.negated, .established, .established, .abusiveLogging345Para2, .negated, .largeOrSerious, .negated⟩ =
      some ⟨.abusiveLogging345Para2, .upToThreeYearsDetentionOrSurveillance, .concurrentOrStandaloneFine, false⟩ ∧
    evaluateArt344And345PlantsAndForests.expected
      ⟨.negated, .established, .established, .abusiveLogging345Para2, .negated, .especiallyHuge, .negated⟩ =
      some ⟨.abusiveLogging345Para2, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    evaluateArt344And345PlantsAndForests.expected
      ⟨.negated, .established, .established, .acquiringTransportingIllegalTimber345Para3, .negated, .hugeOrEspeciallySerious, .negated⟩ = none ∧
    evaluateArt344And345PlantsAndForests.expected
      ⟨.negated, .negated, .established, .acquiringTransportingIllegalTimber345Para3, .established, .largeOrSerious, .negated⟩ =
      some ⟨.acquiringTransportingIllegalTimber345Para3, .upToThreeYearsDetentionOrSurveillance, .concurrentOrStandaloneFine, false⟩ ∧
    evaluateArt344And345PlantsAndForests.expected
      ⟨.negated, .negated, .established, .acquiringTransportingIllegalTimber345Para3, .established, .hugeOrEspeciallySerious, .negated⟩ =
      some ⟨.acquiringTransportingIllegalTimber345Para3, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    (envCustodialMonthBounds.expected .threeToSevenYearsFixedTerm).2 + 96 =
      (envCustodialMonthBounds.expected .sevenYearsOrMoreFixedTerm).2 := by
  decide

/-- 定理 22：第345条第4款国家级自然保护区林木犯罪法定从重触发充要定理（仅在成立盗伐林木罪或滥伐林木罪且位于国家级自然保护区内时触发，排除第344条与第345条第3款事后收购运输）。 -/
theorem art345Para4_nationalNatureReserve_loggingAggravation_iff :
    ∀ (f : PlantAndForestFacts) (band : EnvSentenceBand),
      evaluateArt344And345PlantsAndForests.expected f = some band →
        (band.mandatoryHeavierWithinRange = true ↔
          (band.offence = .theftOfTrees345Para1 ∨ band.offence = .abusiveLogging345Para2) ∧
          f.inNationalLevelNatureReserve = .established) := by
  intro f band hEval
  dsimp only [evaluateArt344And345PlantsAndForests] at hEval
  rcases f with ⟨p344, vLaw, act, mode, knows, tier, inRes⟩
  cases act
  · cases p344
    · cases vLaw
      · cases tier <;> simp at hEval <;> subst hEval <;> simp
      · simp at hEval
      · simp at hEval
    · cases mode
      · cases tier <;> simp at hEval <;> subst hEval <;> cases inRes <;> simp
      · cases vLaw
        · cases tier <;> simp at hEval <;> subst hEval <;> cases inRes <;> simp
        · simp at hEval
        · simp at hEval
      · cases knows
        · cases tier <;> simp at hEval <;> subst hEval <;> simp
        · simp at hEval
        · simp at hEval
    · cases mode
      · cases tier <;> simp at hEval <;> subst hEval <;> cases inRes <;> simp
      · cases vLaw
        · cases tier <;> simp at hEval <;> subst hEval <;> cases inRes <;> simp
        · simp at hEval
        · simp at hEval
      · cases knows
        · cases tier <;> simp at hEval <;> subst hEval <;> simp
        · simp at hEval
        · simp at hEval
  · simp at hEval
  · simp at hEval

/-! ## 六、第346条全节单位犯罪双罚制与自然人 1:1 同标准铁律（第346条 × 《法释〔2023〕7号》第13条 × 《法释〔2016〕25号》第9条） -/

/-- 第346条单位犯罪中自然人责任主体的身份类别。 -/
@[legal_model, legal_non_action] inductive UnitResponsiblePersonRole where
  | directlyResponsibleSupervisor
  | otherDirectlyResponsiblePersonnel
  | nonResponsibleOrdinaryEmployee
  deriving DecidableEq, Repr

@[legal_model] def unitResponsiblePersonRoles :
    LegalModel (List UnitResponsiblePersonRole) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 346 "1"
        "单位犯本节第三百三十八条至第三百四十五条规定之罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照本节各该条的规定处罚。"
     supporting := [
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 13, "1"⟩,
          "单位实施本解释规定的犯罪的，依照本解释规定的定罪量刑标准，对直接负责的主管人员和其他直接责任人员定罪处罚，并对单位判处罚金。"⟩,
        .authoritativeInterpretation, "单位实施环境污染解释规定犯罪的，依照本解释规定的定罪量刑标准对直接负责的主管人员和其他直接责任人员定罪处罚，并对单位判处罚金。"⟩,
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 9, "1"⟩,
          "单位犯刑法第三百四十三条规定之罪的，依照本解释规定的相应自然人犯罪的定罪量刑标准，对直接负责的主管人员和其他直接责任人员定罪处罚，并对单位判处罚金。"⟩,
        .authoritativeInterpretation, "单位犯刑法第343条规定之罪的，依照本解释规定的相应自然人犯罪的定罪量刑标准对直接负责的主管人员和其他直接责任人员定罪处罚，并对单位判处罚金。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第346条及两部司法解释统一将单位犯罪自然人追责对象界定为直接负责的主管人员和其他直接责任人员，排除无直接责任的普通雇员。"
     scopeNote := "单位本身独立判处罚金，直接责任人员适用与自然人犯罪完全相同的 1:1 定罪量刑标准。" },
   [.directlyResponsibleSupervisor,
    .otherDirectlyResponsiblePersonnel,
    .nonResponsibleOrdinaryEmployee]⟩

@[legal_model] def unitResponsiblePersonRoleTerms :
    LegalModel.EnumerationMapping unitResponsiblePersonRoles :=
  { entries := [
      ("直接负责的主管人员", [.directlyResponsibleSupervisor]),
      ("其他直接责任人员", [.otherDirectlyResponsiblePersonnel]),
      ("对单位判处罚金", [.nonResponsibleOrdinaryEmployee])] }

/-- 第346条单位犯本节第338条至第345条之罪的双罚制裁决结构：对单位判处罚金标记 + 直接责任人员量刑幅度。 -/
@[legal_model] structure Section6UnitDualPunishmentResult where
  unitMandatoryFine : Bool
  individualSentence : Option EnvSentenceBand
  deriving DecidableEq, Repr

/-- 第346条联读《法释〔2023〕7号》第13条、《法释〔2016〕25号》第9条：全节单位犯罪双罚制与自然人 1:1 同标准映射模型。 -/
@[legal_model] def evaluateArt346SectionWideUnitDualPunishment :
    LegalModel (FactStatus → UnitResponsiblePersonRole → Option EnvSentenceBand → Section6UnitDualPunishmentResult) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 346 "1"
        "单位犯本节第三百三十八条至第三百四十五条规定之罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照本节各该条的规定处罚。"
     supporting := [
       ⟨⟨⟨.pending "fashi_2023_7" "最高人民法院、最高人民检察院关于办理环境污染刑事案件适用法律若干问题的解释",
          "2026-03-30", 13, "1"⟩,
          "单位实施本解释规定的犯罪的，依照本解释规定的定罪量刑标准，对直接负责的主管人员和其他直接责任人员定罪处罚，并对单位判处罚金。"⟩,
        .authoritativeInterpretation, "环境污染单位犯罪适用与自然人完全相同的定罪量刑标准并对单位判处罚金。"⟩,
       ⟨⟨⟨.pending "fashi_2016_25" "最高人民法院、最高人民检察院关于办理非法采矿、破坏性采矿刑事案件适用法律若干问题的解释",
          "2016-12-01", 9, "1"⟩,
          "单位犯刑法第三百四十三条规定之罪的，依照本解释规定的相应自然人犯罪的定罪量刑标准，对直接负责的主管人员和其他直接责任人员定罪处罚，并对单位判处罚金。"⟩,
        .authoritativeInterpretation, "非法采矿、破坏性采矿单位犯罪适用相应自然人犯罪定罪量刑标准并对单位判处罚金。"⟩]
     methods := [.literal, .systematic]
     conclusion := "本节第338条至第345条任一罪名由单位实施且达到该条自然人入罪标准时，对单位必判处罚金；对直接负责的主管人员和其他直接责任人员严格按该自然人量刑档位（含自由刑、罚金及从重标志）定罪处罚，无直接责任人员不负个人刑责。"
     scopeNote := "若非单位意志或未达自然人入罪标准，则不触发单位罚金；非单位犯罪时自然人直接适用各该条自然人裁决。" },
   fun committedByUnit role naturalPersonBand =>
     match naturalPersonBand with
     | none => ⟨false, none⟩
     | some band =>
       if committedByUnit == .established then
         let personLiable :=
           (role == .directlyResponsibleSupervisor) ||
           (role == .otherDirectlyResponsiblePersonnel)
         ⟨true, if personLiable then some band else none⟩
       else
         ⟨false, some band⟩⟩

/-- 定理 23：第346条全节（第338条至第345条全部十二项罪名）单位犯罪双罚制充要定理：单位必处罚金当且仅当系单位实施且达各该条入罪标准；个人获刑当且仅当达入罪标准且（非单位犯罪或具有直接负责主管人员/其他直接责任人员身份）。 -/
theorem art346_sectionWide_unitDualPunishment_iff :
    ∀ (byUnit : FactStatus) (role : UnitResponsiblePersonRole) (natBand : Option EnvSentenceBand),
      ((evaluateArt346SectionWideUnitDualPunishment.expected byUnit role natBand).unitMandatoryFine = true ↔
        byUnit = .established ∧ natBand.isSome = true) ∧
      (∀ b : EnvSentenceBand,
        (evaluateArt346SectionWideUnitDualPunishment.expected byUnit role (some b)).individualSentence = some b ↔
          byUnit ≠ .established ∨
          role = .directlyResponsibleSupervisor ∨
          role = .otherDirectlyResponsiblePersonnel) ∧
      (evaluateArt346SectionWideUnitDualPunishment.expected byUnit role none = ⟨false, none⟩) := by
  intro byUnit role natBand
  refine ⟨?_, ?_, rfl⟩
  · dsimp only [evaluateArt346SectionWideUnitDualPunishment]
    cases byUnit <;> cases natBand <;> simp
  · intro b
    dsimp only [evaluateArt346SectionWideUnitDualPunishment]
    cases byUnit <;> cases role <;> simp

/-- 定理 24：第346条 × 《法释〔2023〕7号》第13条 × 《法释〔2016〕25号》第9条“单位与自然人 1:1 完全同标准”铁律：
对任意第338条污染环境事实（3吨/100吨危废、30万/100万损失、第三档7年以上）及任意第343条非法采矿与破坏性采矿事实（10万/5万/50万/25万），单位直接负责的主管人员和其他直接责任人员所适用的量刑档位与自然人单独犯罪在每一个分值与千克上 1:1 恒等。 -/
theorem art346_fashi2023Art13_fashi2016Art9_oneToOne_sameThreshold_invariance :
    (∀ (f : Art338PollutionFacts) (role : UnitResponsiblePersonRole),
      (role = .directlyResponsibleSupervisor ∨ role = .otherDirectlyResponsiblePersonnel) →
      (evaluateArt346SectionWideUnitDualPunishment.expected .established role
        (routeArt338PollutionSentence.expected f)).individualSentence =
        routeArt338PollutionSentence.expected f) ∧
    (∀ (t : MiningProvincialThresholds) (m : MiningOffenceFacts) (role : UnitResponsiblePersonRole),
      (role = .directlyResponsibleSupervisor ∨ role = .otherDirectlyResponsiblePersonnel) →
      (evaluateArt346SectionWideUnitDualPunishment.expected .established role
        (evaluateArt343Para1IllegalMining.expected t m)).individualSentence =
        evaluateArt343Para1IllegalMining.expected t m ∧
      (evaluateArt346SectionWideUnitDualPunishment.expected .established role
        (evaluateArt343Para2DestructiveMining.expected t m)).individualSentence =
        evaluateArt343Para2DestructiveMining.expected t m) := by
  refine ⟨?_, ?_⟩
  · intro f role hRole
    rcases hRole with rfl | rfl <;>
      cases routeArt338PollutionSentence.expected f <;>
      rfl
  · intro t m role hRole
    rcases hRole with rfl | rfl
    · constructor
      · cases evaluateArt343Para1IllegalMining.expected t m <;> rfl
      · cases evaluateArt343Para2DestructiveMining.expected t m <;> rfl
    · constructor
      · cases evaluateArt343Para1IllegalMining.expected t m <;> rfl
      · cases evaluateArt343Para2DestructiveMining.expected t m <;> rfl

/-- 典型实务校准验证：实行排污许可重点管理的单位负责人指使第三方监测运维人员篡改自动监测数据并通过渗坑偷排含镉（第一类重金属）超标4倍废液 120 吨（`120_000` kg），致县级城区集中式饮用水水源中断 14 小时（第二档 `36..84`月并处罚金，竞合反超第286条基本档 `0..60`月，且单位双罚 1:1 同档）。 -/
private theorem typicalCase_keyUnitAutoMonitoringTamper_and_countyWater14h_calibration :
    let zeroEcon : PollutionEconomicAndWindowFacts := ⟨0, 0, 0, 0, 0, (⟨2024, 1, 1⟩, ⟨2024, 1, 1⟩)⟩
    let zeroAgg : PollutionAggravationFacts := ⟨.negated, .negated, .negated, .negated, .negated⟩
    let base : Art338PollutionFacts :=
      { violatesStateRegulations := .established, dischargesRadioactiveInfectiousOrToxic := .negated,
        inKeyProtectedZone := .negated, inStateMajorRiverOrLake := .negated, illegalHazardousWasteKg := 0,
        classIHeavyMetalLimit := 0, classIHeavyMetalActual := 0, classIIHeavyMetalLimit := 0, classIIHeavyMetalActual := 0,
        hasRegulatoryEvasionMethod := .negated, inHeavyPollutionWeatherAlert := .negated,
        exceedsTotalControlledAirPollutant := .negated, priorWeatherAlertAdminPenalties := 0,
        isKeyDischargePermitUnitStaff := .negated, tampersOrInterferesAutoMonitoring := .negated,
        dischargesAutoMonitoredPollutant := .negated, priorToxicDischargeAdminPenalties := 0,
        economics := zeroEcon, waterInterruptionLevel := none, waterInterruptionHours := 0,
        keyZoneEcoDegradationOrSevereWildlifeDamage := .negated, majorWaterEcoDegradationOrSevereAquaticDamage := .negated,
        keyZoneMainEcosystemSevereDegradationOrLandscapeDestroyed := .negated,
        keyZoneStateProtectedSpeciesOrHabitatSeverelyDestroyed := .negated, keyZoneOtherEspeciallySerious := .negated,
        majorWaterEcosystemSevereDegradation := .negated, majorWaterStateProtectedSpeciesSeverelyDestroyed := .negated,
        majorWaterOtherEspeciallySerious := .negated, permanentBasicFarmlandDestroyedMu := 0,
        publicWelfareForestDestroyedMu := 0, otherAgriLandDestroyedMu := 0, otherLandDestroyedMu := 0,
        forestTreesDeadCubicMeters := 0, saplingsDeadCount := 0, evacuatedRelocatedPeople := 0,
        poisonedPeople := 0, minorInjuries := 0, seriousInjuriesOrIllnesses := 0, severeDisabilitiesOrDeaths := 0,
        otherSeriousPollution := .negated, otherSeriousCircumstances := .negated, aggravation := zeroAgg }
    let caseFacts : Art338PollutionFacts :=
      { base with dischargesRadioactiveInfectiousOrToxic := .established,
                   illegalHazardousWasteKg := 120_000,
                   classIHeavyMetalLimit := 5,
                   classIHeavyMetalActual := 25,
                   hasRegulatoryEvasionMethod := .established,
                   isKeyDischargePermitUnitStaff := .established,
                   tampersOrInterferesAutoMonitoring := .established,
                   dischargesAutoMonitoredPollutant := .established,
                   waterInterruptionLevel := some .countyUrbanCentralized,
                   waterInterruptionHours := 14 }
    routeArt338PollutionSentence.expected caseFacts =
      some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩ ∧
    evaluateAutoMonitoringConcurrence.expected
      ⟨.negated, .established, some .tier2SeriousCircumstances3To7Y, .established, .negated, .established⟩ =
      (some .pollutionArt338, true) ∧
    evaluateArt346SectionWideUnitDualPunishment.expected .established .directlyResponsibleSupervisor
      (routeArt338PollutionSentence.expected caseFacts) =
      ⟨true, some ⟨.environmentalPollution338, .threeToSevenYearsFixedTerm, .mandatoryConcurrentFine, false⟩⟩ := by
  decide

/-- 全部法律模型主法源与辅助法源的条款定位审计：固定每个模型引用的条、款位置，防止法源错位。 -/
example :
    let positions := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (r.source :: r.supporting.map (·.source)).map fun t =>
        (t.provision.article, t.provision.paragraph)
    [envCustodialTiers.reading,
     envPropertyPenaltyModes.reading,
     section6ResourceOffences.reading,
     envCustodialMonthBounds.reading,
     envMonthsWithinTier.reading,
     toxicSubstanceCategories.reading,
     heavyMetalClasses.reading,
     regulatoryEvasionMethods.reading,
     drinkingWaterSourceLevels.reading,
     pollutionAggravatingFactors.reading,
     art338SeverityTiers.reading,
     heavyMetalExceedsThreshold.reading,
     computePollutionEconomicMetrics.reading,
     qualifiesArt338Tier1SeriousPollution.reading,
     qualifiesArt338Tier2SeriousCircumstances.reading,
     qualifiesArt338Tier3SevenYearsOrMore.reading,
     hasFashi2023Art5Aggravation.reading,
     qualifiesFashi2023Art4ImportedWasteMajorHarm.reading,
     routeArt338PollutionSentence.reading,
     pollutionConcurrenceOutcomes.reading,
     ecologicalRemediationDispositions.reading,
     evaluateAutoMonitoringConcurrence.reading,
     evaluateUnlicensedHazardousWaste.reading,
     evaluateEcologicalRemediationLeniency.reading,
     envPollutionJIEditions.reading,
     evaluateEnvIntermediaryAndCheatTools.reading,
     unlicensedMiningForms.reading,
     miningZoneCategories.reading,
     miningExtractionDomains.reading,
     miningAncillaryOutcomes.reading,
     validMiningProvincialThresholds.reading,
     qualifiesIllegalMiningConductGate.reading,
     evaluateArt343Para1IllegalMining.reading,
     evaluateArt343Para2DestructiveMining.reading,
     evaluateFashi2016Art10MiningExemption.reading,
     evaluateFashi2016Art11HiredLaborer.reading,
     evaluateFashi2016Art7DownstreamMineralProceeds.reading,
     wildlifeProtectionTracks.reading,
     protectedNaturalAreaLevels.reading,
     forestTimberModes.reading,
     timberScaleTiers.reading,
     evaluateArt341Wildlife.reading,
     evaluateArt342And342_1LandAndProtectedArea.reading,
     evaluateArt344And345PlantsAndForests.reading,
     unitResponsiblePersonRoles.reading,
     evaluateArt346SectionWideUnitDualPunishment.reading].map positions =
    [[(338, "1"), (343, "1"), (341, "1"), (286, "1")],
     [(341, "1"), (341, "2"), (338, "1"), (286, "1")],
     [(346, "1"), (338, "1"), (341, "1"), (341, "2"), (341, "3"), (342, "1"), ((.inserted 342 1), "1"), (343, "1"), (343, "2"), (344, "1"), (345, "1"), (345, "2"), (345, "3")],
     [(99, "1"), (45, "1"), (338, "1"), (341, "1"), (286, "1")],
     [(45, "1"), (99, "1"), (338, "1")],
     [(17, "1"), (15, "1"), (15, "2"), (16, "1")],
     [(1, "1"), (14, "1"), (14, "2")],
     [(1, "1"), (20, "1")],
     [(3, "1"), (1, "1"), (2, "1")],
     [(5, "1")],
     [(338, "1"), (338, "1.1"), (338, "1.2"), (338, "1.3"), (338, "1.4")],
     [(1, "1"), (17, "1")],
     [(19, "3"), (19, "1"), (19, "2")],
     [(1, "1"), (338, "1"), (19, "1"), (19, "3")],
     [(2, "1"), (338, "1")],
     [(3, "1"), (338, "1"), (338, "1.1"), (338, "1.2"), (338, "1.3"), (338, "1.4")],
     [(5, "1")],
     [(4, "1"), (2, "1")],
     [(338, "1"), (1, "1"), (2, "1"), (3, "1"), (5, "1")],
     [(11, "2"), (11, "1"), (7, "1"), (7, "2"), (8, "1"), (9, "1"), (10, "1"), (10, "2"), (10, "3"), (10, "4")],
     [(6, "1"), (12, "1")],
     [(11, "2"), (338, "2"), (286, "1"), (286, "2"), (11, "1"), (11, "3")],
     [(7, "1"), (7, "2"), (8, "1"), (18, "1"), (19, "4"), (9, "1")],
     [(6, "1"), (12, "1")],
     [(3, "1"), (1, "1"), (4, "2"), (20, "1")],
     [(10, "1"), (229, "1"), (285, "2"), (285, "3"), (10, "2"), (10, "3"), (10, "4"), (3, "1"), (10, "1")],
     [(2, "1"), (1, "1")],
     [(3, "1"), (6, "1")],
     [(4, "1"), (5, "1"), (16, "1")],
     [(10, "1"), (11, "1"), (7, "1"), (7, "2"), (12, "1"), (12, "2")],
     [(15, "1"), (3, "1"), (6, "1")],
     [(2, "1"), (343, "1"), (1, "1"), (4, "1"), (5, "1")],
     [(343, "1"), (3, "1"), (3, "2"), (4, "2"), (5, "2"), (8, "1"), (13, "1"), (13, "2"), (14, "1")],
     [(343, "2"), (6, "1"), (8, "1")],
     [(10, "1")],
     [(11, "1")],
     [(7, "1"), (7, "2"), (312, "1")],
     [(341, "1"), (341, "2"), (341, "3")],
     [((.inserted 342 1), "1"), (345, "4"), (342, "1")],
     [(345, "1"), (345, "2"), (345, "3")],
     [(345, "1"), (345, "3")],
     [(341, "3"), (341, "1"), (341, "2")],
     [((.inserted 342 1), "1"), ((.inserted 342 1), "2"), (342, "1")],
     [(345, "1"), (344, "1"), (345, "2"), (345, "3"), (345, "4")],
     [(346, "1"), (13, "1"), (9, "1")],
     [(346, "1"), (13, "1"), (9, "1")]] := rfl

end CnLaw.Semantics.Criminal.GeneralProvisions.EnvironmentalAndResourceCrimes
