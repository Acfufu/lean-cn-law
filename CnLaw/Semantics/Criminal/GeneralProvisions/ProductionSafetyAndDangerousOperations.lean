import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国刑法》危害生产安全犯罪、危险作业罪、不报谎报安全事故罪及两高两部司法解释模型

主法源：《中华人民共和国刑法》（2023-12-29 第十四届全国人大常委会第七次会议《中华人民共和国刑法修正案（十二）》修正、
2024-03-01 施行现行有效文本，`cn_08_001`，版别 `"2024-03-01"`）第37条之一、第45条、第72条、第99条、第134条、第134条之一、
第135条、第135条之一、第136条、第137条、第138条、第139条、第139条之一（并关联转致与并罚条款第146条、第229条、
第232条、第234条、第389条、第393条、第397条、第402条）。
配套司法解释：
1. 《最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释》（`法释〔2015〕22号`，
   2015-12-16 施行，待登记标识 `fashi_2015_22`，版别 `"2015-12-16"`，第1条至第17条）；
2. 《最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）》（`法释〔2022〕19号`，
   2022-12-19 施行，待登记标识 `fashi_2022_19`，版别 `"2022-12-19"`，第1条至第12条）。

阅读与核验导航：
1. **共用自由刑六档幅度、第99条本数包含、第45条单罪有期徒刑十五年封顶与第137条唯一必并罚金**：
   统一以整月（`1 年 = 12 个月`）刻画第134条至第139条之一涉及的六档主刑幅度（`0..12` 含管制、`0..36`、`36..84`、
   `0..60`、`60..120` 及第134条第2款加重档联读总则第45条后的 `60..180` 个月），证成第137条工程重大安全事故罪在十项
   生产安全与事故罪名中唯一必并处罚金。
2. **犯罪主体分层与第134条第2款“强令他人违章冒险作业”对“冒险组织作业”二分（《法释〔2015〕22号》第1至4条 × 《法释〔2022〕19号》第1、2条）**：
   区分负有组织、指挥、管理职责的负责人、管理人员、实际控制人、投资人，负有安全设施管理维护职责人员，其他负有报告职责人员，
   以及直接从事生产、作业的一线人员；证成第134条第1款与第134条之一覆盖一线作业人员与管理控制层双类主体，而第134条第2款严格限于
   组织指挥管理及实控投资主体；并核验《法释〔2022〕19号》第1条将威逼胁迫或职权强制型“强令他人违章冒险作业”（一般事故隐患即可成立）
   与明知重大事故隐患不排除或故意掩盖型“冒险组织作业”（无须强制威逼）精确二分。
3. **伤亡与直接经济损失分值阶梯、第134条第2款五年以上起刑跳升及第138、139条特殊门禁（《法释〔2015〕22号》第6、7条）**：
   以整数“分”（`1 元 = 100 分`，`100 万元 = 100_000_000 分`，`500 万元 = 500_000_000 分`）精确刻画基本入罪档（死亡 `≥ 1` 人、
   重伤 `≥ 3` 人或直接经济损失 `≥ 100_000_000` 分）与加重升格档（死亡 `≥ 3` 人、重伤 `≥ 10` 人或直接经济损失 `≥ 500_000_000` 分且负事故主要责任，
   或其他特别恶劣情形）；证成第134条第2款加重档法定最低刑较第134条第1款严格跳升24个月（`60` 个月对 `36` 个月）、单罪最高刑跳升96个月（`180` 个月对 `84` 个月），
   并证成第138条教育设施重大安全事故罪纯经济损失不入罪门禁及第139条消防监督机构通知改正前置门禁。
4. **事故后瞒报逃匿抢救阻挠升格、第139条之一并罚、故意阻挠隐藏遗弃转化故意杀人伤害与从重从轻并罚（《法释〔2015〕22号》第8至15条）**：
   核验第139条之一“情节严重”（增加 `1` 死 / `3` 重伤 / `100万` 损失或四类贻误抢救行为，`0..36` 个月）与“情节特别严重”
   （增加 `3` 死 / `10` 重伤 / `500万` 损失或暴力胁迫命令阻止报告致后果扩大，`36..84` 个月）、第9条非报告职责人员串通共犯、
   初发基本档伤亡因逃匿破坏现场贻误抢救导致总伤亡升入加重档或同第139条之一数罪并罚、第10条故意阻挠抢救或隐藏遗弃被害人转致第232条/第234条，
   以及第12至15条七项从重情节、行贿受贿贪污数罪并罚、积极抢救赔偿酌情从轻与安全监管渎职分流。
5. **《刑法修正案（十一）》第134条之一危险作业罪三项行为、行政责令前置门禁、实害转化与排险从宽（《法释〔2022〕19号》第2至5、10、11条）**：
   证成无实际伤亡损失（`0` 死 `0` 伤 `0` 分）即可凭三项行为之一耦合“现实危险”入罪（`0..12` 个月）、第2项拒不执行严格以依法作出的行政停产停工整改决定为必要前提
   （无行政责令时纵有重大事故隐患亦不成立第2项，行贿规避构成行贿罪的数罪并罚）、发生实害重大伤亡时依第5条转按第134至139条较重实害罪名定罪处罚，
   以及第10、11条积极配合排除隐患认罪认罚三阶从宽免罚与行政移送。
6. **缓刑法定禁区、考验期禁止令与第37条之一三至五年职业禁止双轨及安全评价中介失范（《法释〔2015〕22号》第16条 × 《法释〔2022〕19号》第6至9条）**：
   结合总则第72条证成第134条第2款加重档（`≥ 60` 个月）、第137条加重档（`60..120` 个月）及一切超过36个月宣告刑或不符合四项实质条件情形的缓刑法定排除，
   核验第16条缓刑考验期内特定活动禁止令同刑罚执行完毕或假释之日起36至60个月安全生产职业禁止的双轨边界，
   并完整覆盖《法释〔2022〕19号》第6至9条安全评价中介人员第229条故意提供虚假证明文件（事故损失 `50 万元` 即 `50_000_000` 分或违法所得 `10 万元` 入罪）
   与出具证明文件重大失实（事故损失 `100 万元` 即 `100_000_000` 分入罪）的定罪门槛不对称及单位双罚。

模型边界：每次针对同一责任主体与同一生产作业或事故处置事实做三值逻辑要件核验（`.established` / `.negated` / `.undetermined`）
及法定刑幅度匹配；事故技术鉴定细节、自首立功等总则量刑调节及第69条数罪并罚具体合并执行刑期由外部证据与刑法总则专题另核。
-/

namespace CnLaw.Semantics.Criminal.GeneralProvisions.ProductionSafetyAndDangerousOperations
open CnLaw CnLaw.Organization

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

@[legal_auxiliary "三值逻辑否定之否定充要引理"]
private theorem not_negated_iff (a : FactStatus) :
    a.not = .negated ↔ a = .established := by
  cases a <;> decide

@[legal_auxiliary "布尔转三值确证充要引理"]
private theorem ofBool_established_iff (p : Prop) [Decidable p] :
    FactStatus.ofBool (decide p) = .established ↔ p := by
  by_cases hp : p <;> simp [FactStatus.ofBool, hp]

@[legal_auxiliary "布尔转三值否定充要引理"]
private theorem ofBool_negated_iff (p : Prop) [Decidable p] :
    FactStatus.ofBool (decide p) = .negated ↔ ¬p := by
  by_cases hp : p <;> simp [FactStatus.ofBool, hp]

/-! ## 一、共用自由刑六档幅度、第99条本数包含、第45条十五年上限与罚金配置（第99、45、134至139条之一） -/

/-- 第134条至第139条之一涉及的六档自由刑幅度。 -/
@[legal_model, legal_non_action] inductive ProductionCustodialTier where
  | upToOneYearDetentionOrSurveillance
  | upToThreeYearsOrDetention
  | threeToSevenYearsFixedTerm
  | upToFiveYearsOrDetention
  | fiveToTenYearsFixedTerm
  | fiveYearsOrMoreFixedTerm
  deriving DecidableEq, Repr

@[legal_model] def productionCustodialTiers :
    LegalModel (List ProductionCustodialTier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 134 "1"
        "在生产、作业中违反有关安全管理的规定，因而发生重大伤亡事故或者造成其他严重后果的，处三年以下有期徒刑或者拘役；情节特别恶劣的，处三年以上七年以下有期徒刑。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 134 "2"
        "强令他人违章冒险作业，或者明知存在重大事故隐患而不排除，仍冒险组织作业，因而发生重大伤亡事故或者造成其他严重后果的，处五年以下有期徒刑或者拘役；情节特别恶劣的，处五年以上有期徒刑。",
        .relatedProvision, "第134条第2款分设五年以下有期徒刑或者拘役与五年以上有期徒刑两档。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 134 1) "1"
        "在生产、作业中违反有关安全管理的规定，有下列情形之一，具有发生重大伤亡事故或者其他严重后果的现实危险的，处一年以下有期徒刑、拘役或者管制：",
        .relatedProvision, "第134条之一危险作业罪配置一年以下有期徒刑、拘役或者管制。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 137 "1"
        "建设单位、设计单位、施工单位、工程监理单位违反国家规定，降低工程质量标准，造成重大安全事故的，对直接责任人员，处五年以下有期徒刑或者拘役，并处罚金；后果特别严重的，处五年以上十年以下有期徒刑，并处罚金。",
        .relatedProvision, "第137条工程重大安全事故罪加重档为五年以上十年以下有期徒刑。"⟩]
     methods := [.literal, .systematic]
     conclusion := "危害生产安全与安全事故报告犯罪体系共涵盖一年以下（含拘役、管制）、三年以下、三至七年、五年以下、五至十年、五年以上有期徒刑六档主刑。"
     scopeNote := "第134条第2款“五年以上有期徒刑”的单罪有期徒刑上限依总则第45条为十五年（180个月）。" },
   [.upToOneYearDetentionOrSurveillance,
    .upToThreeYearsOrDetention,
    .threeToSevenYearsFixedTerm,
    .upToFiveYearsOrDetention,
    .fiveToTenYearsFixedTerm,
    .fiveYearsOrMoreFixedTerm]⟩

@[legal_model] def productionCustodialTierTerms :
    LegalModel.EnumerationMapping productionCustodialTiers :=
  { entries := [
      ("处一年以下有期徒刑、拘役", [.upToOneYearDetentionOrSurveillance]),
      ("处三年以下有期徒刑或者拘役", [.upToThreeYearsOrDetention]),
      ("处三年以上七年以下有期徒刑", [.threeToSevenYearsFixedTerm]),
      ("处五年以下有期徒刑或者拘役", [.upToFiveYearsOrDetention]),
      ("处五年以上十年以下有期徒刑", [.fiveToTenYearsFixedTerm]),
      ("处五年以上有期徒刑。", [.fiveYearsOrMoreFixedTerm])] }

/-- 第134条至第139条之一的附加罚金刑配置：无罚金刑 vs 必并处罚金。 -/
@[legal_model, legal_non_action] inductive ProductionFineMode where
  | noFine
  | mandatoryConcurrentFine
  deriving DecidableEq, Repr

@[legal_model] def productionFineModes :
    LegalModel (List ProductionFineMode) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 137 "1"
        "建设单位、设计单位、施工单位、工程监理单位违反国家规定，降低工程质量标准，造成重大安全事故的，对直接责任人员，处五年以下有期徒刑或者拘役，并处罚金；后果特别严重的，处五年以上十年以下有期徒刑，并处罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 134 "1"
        "在生产、作业中违反有关安全管理的规定，因而发生重大伤亡事故或者造成其他严重后果的，处三年以下有期徒刑或者拘役；情节特别恶劣的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "第134条等其余生产安全与事故报告罪名不设附加罚金刑。"⟩]
     methods := [.literal, .systematic]
     conclusion := "生产安全犯罪群分设无附加罚金刑与必并处罚金两类财产刑配置。"
     scopeNote := "仅表征分则第134条至第139条之一法定罚金规则；第229条中介组织犯罪罚金另依第229条核定。" },
   [.noFine, .mandatoryConcurrentFine]⟩

@[legal_model] def productionFineModeTerms :
    LegalModel.EnumerationMapping productionFineModes :=
  { entries := [
      ("处三年以下有期徒刑或者拘役；", [.noFine]),
      ("并处罚金", [.mandatoryConcurrentFine])] }

/-- 第134条至第139条之一涵盖的十项生产安全与安全事故罪名条款。 -/
@[legal_model, legal_non_action] inductive ProductionSafetyOffence where
  | majorLiabilityAccident134Para1
  | forcedOrRecklessOrg134Para2
  | dangerousOperations134_1
  | majorLaborSafety135
  | largeMassEvent135_1
  | dangerousArticles136
  | engineeringQuality137
  | educationalFacilities138
  | fireSafetyLiability139
  | nonReportingFalseReporting139_1
  deriving DecidableEq, Repr

@[legal_model] def productionSafetyOffences :
    LegalModel (List ProductionSafetyOffence) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 134 "1"
        "在生产、作业中违反有关安全管理的规定，因而发生重大伤亡事故或者造成其他严重后果的，处三年以下有期徒刑或者拘役；情节特别恶劣的，处三年以上七年以下有期徒刑。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 134 "2"
        "强令他人违章冒险作业，或者明知存在重大事故隐患而不排除，仍冒险组织作业，因而发生重大伤亡事故或者造成其他严重后果的，处五年以下有期徒刑或者拘役；情节特别恶劣的，处五年以上有期徒刑。",
        .relatedProvision, "第134条第2款强令、组织他人违章冒险作业罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 134 1) "1"
        "在生产、作业中违反有关安全管理的规定，有下列情形之一，具有发生重大伤亡事故或者其他严重后果的现实危险的，处一年以下有期徒刑、拘役或者管制：",
        .relatedProvision, "第134条之一危险作业罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 135 "1"
        "安全生产设施或者安全生产条件不符合国家规定，因而发生重大伤亡事故或者造成其他严重后果的，对直接负责的主管人员和其他直接责任人员，处三年以下有期徒刑或者拘役；情节特别恶劣的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "第135条重大劳动安全事故罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 135 1) "1"
        "举办大型群众性活动违反安全管理规定，因而发生重大伤亡事故或者造成其他严重后果的，对直接负责的主管人员和其他直接责任人员，处三年以下有期徒刑或者拘役；情节特别恶劣的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "第135条之一大型群众性活动重大安全事故罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 136 "1"
        "违反爆炸性、易燃性、放射性、毒害性、腐蚀性物品的管理规定，在生产、储存、运输、使用中发生重大事故，造成严重后果的，处三年以下有期徒刑或者拘役；后果特别严重的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "第136条危险物品肇事罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 137 "1"
        "建设单位、设计单位、施工单位、工程监理单位违反国家规定，降低工程质量标准，造成重大安全事故的，对直接责任人员，处五年以下有期徒刑或者拘役，并处罚金；后果特别严重的，处五年以上十年以下有期徒刑，并处罚金。",
        .relatedProvision, "第137条工程重大安全事故罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 138 "1"
        "明知校舍或者教育教学设施有危险，而不采取措施或者不及时报告，致使发生重大伤亡事故的，对直接责任人员，处三年以下有期徒刑或者拘役；后果特别严重的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "第138条教育设施重大安全事故罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 139 "1"
        "违反消防管理法规，经消防监督机构通知采取改正措施而拒绝执行，造成严重后果的，对直接责任人员，处三年以下有期徒刑或者拘役；后果特别严重的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "第139条消防责任事故罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 139 1) "1"
        "在安全事故发生后，负有报告职责的人员不报或者谎报事故情况，贻误事故抢救，情节严重的，处三年以下有期徒刑或者拘役；情节特别严重的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "第139条之一不报、谎报安全事故罪。"⟩]
     methods := [.literal, .systematic]
     conclusion := "刑法分则第二章危害公共安全罪第134条至第139条之一构成包含十项具体罪名的生产作业安全与事故报告规范体系。"
     scopeNote := "铁路、航空、道路交通等专门运输事故罪名（第131至133条之二）由专门交通犯罪模块另核。" },
   [.majorLiabilityAccident134Para1,
    .forcedOrRecklessOrg134Para2,
    .dangerousOperations134_1,
    .majorLaborSafety135,
    .largeMassEvent135_1,
    .dangerousArticles136,
    .engineeringQuality137,
    .educationalFacilities138,
    .fireSafetyLiability139,
    .nonReportingFalseReporting139_1]⟩

@[legal_model] def productionSafetyOffenceTerms :
    LegalModel.EnumerationMapping productionSafetyOffences :=
  { entries := [
      ("在生产、作业中违反", [.majorLiabilityAccident134Para1]),
      ("强令他人违章冒险作业", [.forcedOrRecklessOrg134Para2]),
      ("现实危险的", [.dangerousOperations134_1]),
      ("安全生产设施或者安全生产条件", [.majorLaborSafety135]),
      ("举办大型群众性活动", [.largeMassEvent135_1]),
      ("爆炸性、易燃性、放射性", [.dangerousArticles136]),
      ("降低工程质量标准", [.engineeringQuality137]),
      ("明知校舍或者教育教学设施", [.educationalFacilities138]),
      ("违反消防管理法规", [.fireSafetyLiability139]),
      ("不报或者谎报事故情况", [.nonReportingFalseReporting139_1])] }

/-- 生产安全犯罪量刑幅度组合：罪名、自由刑档位及附加罚金配置。 -/
@[legal_model] structure ProductionSentenceBand where
  offence : ProductionSafetyOffence
  custodial : ProductionCustodialTier
  fineMode : ProductionFineMode
  deriving DecidableEq, Repr

/-- 六档自由刑对应的整月数闭区间 `(下限整月, 上限整月)`；第99条“以上、以下、以内，包括本数”，第134条第2款“五年以上有期徒刑”单罪上限联读第45条十五年（180个月）。 -/
@[legal_model] def productionCustodialMonthBounds :
    LegalModel (ProductionCustodialTier → Nat × Nat) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
        "本法所称以上、以下、以内，包括本数。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 45 "1"
        "有期徒刑的期限，除本法第五十条、第六十九条规定外，为六个月以上十五年以下。",
        .relatedProvision, "第45条确定单罪有期徒刑上限为十五年（180个月）。"⟩,
       ⟨productionCustodialTiers.reading.source, .relatedProvision,
        "第134条第1款三年以下（0..36个月）与三至七年（36..84个月）两档。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 134 "2"
        "强令他人违章冒险作业，或者明知存在重大事故隐患而不排除，仍冒险组织作业，因而发生重大伤亡事故或者造成其他严重后果的，处五年以下有期徒刑或者拘役；情节特别恶劣的，处五年以上有期徒刑。",
        .relatedProvision, "第134条第2款五年以下（0..60个月）与五年以上（60..180个月）两档。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 134 1) "1"
        "在生产、作业中违反有关安全管理的规定，有下列情形之一，具有发生重大伤亡事故或者其他严重后果的现实危险的，处一年以下有期徒刑、拘役或者管制：",
        .relatedProvision, "第134条之一一年以下（0..12个月）档位。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 137 "1"
        "建设单位、设计单位、施工单位、工程监理单位违反国家规定，降低工程质量标准，造成重大安全事故的，对直接责任人员，处五年以下有期徒刑或者拘役，并处罚金；后果特别严重的，处五年以上十年以下有期徒刑，并处罚金。",
        .relatedProvision, "第137条五至十年（60..120个月）档位。"⟩]
     methods := [.literal, .systematic]
     conclusion := "按 1 年 = 12 个月及第99条本数包含规则，六档自由刑整月幅度分别为 [0, 12]、[0, 36]、[36, 84]、[0, 60]、[60, 120] 与 [60, 180]。"
     scopeNote := "未标明分则最低年数的基础档位包含拘役（或第134条之一含管制），分则起算下限记为0；刑种内部起刑月数另依总则第38、42、45条核定。" },
   fun
   | .upToOneYearDetentionOrSurveillance => (0, 12)
   | .upToThreeYearsOrDetention => (0, 36)
   | .threeToSevenYearsFixedTerm => (36, 84)
   | .upToFiveYearsOrDetention => (0, 60)
   | .fiveToTenYearsFixedTerm => (60, 120)
   | .fiveYearsOrMoreFixedTerm => (60, 180)⟩

/-- 判断给定自由刑整月数是否落入对应生产安全犯罪法定刑档位闭区间。 -/
@[legal_model] def productionMonthsWithinTier :
    LegalModel (ProductionCustodialTier → Nat → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 45 "1"
        "有期徒刑的期限，除本法第五十条、第六十九条规定外，为六个月以上十五年以下。"
     supporting := [
       ⟨productionCustodialMonthBounds.reading.source, .relatedProvision,
        "第99条规定以上、以下、以内均包括本数。"⟩,
       ⟨productionCustodialTiers.reading.source, .relatedProvision,
        "分则第134条至第139条之一各档自由刑起止年数。"⟩]
     methods := [.literal, .systematic]
     conclusion := "宣告整月数须同时不低于档位下限且不高于档位上限（含本数）。"
     scopeNote := "仅判定单罪分则档位与第45条十五年上限的整月区间归属；数罪并罚超过十五年的情形依第69条另核。" },
   fun tier months =>
     let (lo, hi) := productionCustodialMonthBounds.expected tier
     decide (lo ≤ months ∧ months ≤ hi)⟩

/-- 十项生产安全与安全事故罪名的法定附加罚金配置：唯独第137条工程重大安全事故罪必并处罚金。 -/
@[legal_model] def offenceFineRegime :
    LegalModel (ProductionSafetyOffence → ProductionFineMode) :=
  ⟨{ source := productionFineModes.reading.source
     supporting := productionSafetyOffences.reading.supporting
     methods := [.literal, .systematic]
     conclusion := "第134条至第139条之一十项罪名中，唯独第137条工程重大安全事故罪两档均规定并处罚金，其余九项均无罚金刑。"
     scopeNote := "同时构成受贿、行贿或提供虚假证明文件等其他配有财产刑之罪名的，依并罚或择一重罪规则另核。" },
   fun
   | .engineeringQuality137 => .mandatoryConcurrentFine
   | .majorLiabilityAccident134Para1 => .noFine
   | .forcedOrRecklessOrg134Para2 => .noFine
   | .dangerousOperations134_1 => .noFine
   | .majorLaborSafety135 => .noFine
   | .largeMassEvent135_1 => .noFine
   | .dangerousArticles136 => .noFine
   | .educationalFacilities138 => .noFine
   | .fireSafetyLiability139 => .noFine
   | .nonReportingFalseReporting139_1 => .noFine⟩

theorem art99_and_art45_productionCustodialBounds_edges :
    productionCustodialMonthBounds.expected .upToOneYearDetentionOrSurveillance = (0, 12) ∧
    productionCustodialMonthBounds.expected .upToThreeYearsOrDetention = (0, 36) ∧
    productionCustodialMonthBounds.expected .threeToSevenYearsFixedTerm = (36, 84) ∧
    productionCustodialMonthBounds.expected .upToFiveYearsOrDetention = (0, 60) ∧
    productionCustodialMonthBounds.expected .fiveToTenYearsFixedTerm = (60, 120) ∧
    productionCustodialMonthBounds.expected .fiveYearsOrMoreFixedTerm = (60, 180) ∧
    productionMonthsWithinTier.expected .upToOneYearDetentionOrSurveillance 0 = true ∧
    productionMonthsWithinTier.expected .upToOneYearDetentionOrSurveillance 12 = true ∧
    productionMonthsWithinTier.expected .upToOneYearDetentionOrSurveillance 13 = false ∧
    productionMonthsWithinTier.expected .upToThreeYearsOrDetention 0 = true ∧
    productionMonthsWithinTier.expected .upToThreeYearsOrDetention 36 = true ∧
    productionMonthsWithinTier.expected .upToThreeYearsOrDetention 37 = false ∧
    productionMonthsWithinTier.expected .threeToSevenYearsFixedTerm 35 = false ∧
    productionMonthsWithinTier.expected .threeToSevenYearsFixedTerm 36 = true ∧
    productionMonthsWithinTier.expected .threeToSevenYearsFixedTerm 84 = true ∧
    productionMonthsWithinTier.expected .threeToSevenYearsFixedTerm 85 = false ∧
    productionMonthsWithinTier.expected .upToFiveYearsOrDetention 0 = true ∧
    productionMonthsWithinTier.expected .upToFiveYearsOrDetention 60 = true ∧
    productionMonthsWithinTier.expected .upToFiveYearsOrDetention 61 = false ∧
    productionMonthsWithinTier.expected .fiveToTenYearsFixedTerm 59 = false ∧
    productionMonthsWithinTier.expected .fiveToTenYearsFixedTerm 60 = true ∧
    productionMonthsWithinTier.expected .fiveToTenYearsFixedTerm 120 = true ∧
    productionMonthsWithinTier.expected .fiveToTenYearsFixedTerm 121 = false ∧
    productionMonthsWithinTier.expected .fiveYearsOrMoreFixedTerm 59 = false ∧
    productionMonthsWithinTier.expected .fiveYearsOrMoreFixedTerm 60 = true ∧
    productionMonthsWithinTier.expected .fiveYearsOrMoreFixedTerm 180 = true ∧
    productionMonthsWithinTier.expected .fiveYearsOrMoreFixedTerm 181 = false := by
  decide

theorem productionMonthsWithinTier_iff (tier : ProductionCustodialTier) (months : Nat) :
    productionMonthsWithinTier.expected tier months = true ↔
      (productionCustodialMonthBounds.expected tier).1 ≤ months ∧
      months ≤ (productionCustodialMonthBounds.expected tier).2 := by
  cases tier <;>
    dsimp only [productionMonthsWithinTier, productionCustodialMonthBounds] <;>
    simp

theorem offenceFineRegime_art137_unique_mandatoryFine_iff (off : ProductionSafetyOffence) :
    (offenceFineRegime.expected off = .mandatoryConcurrentFine ↔ off = .engineeringQuality137) ∧
    (offenceFineRegime.expected off = .noFine ↔ off ≠ .engineeringQuality137) := by
  cases off <;> decide

/-! ## 二、犯罪主体分层与第134条第2款“强令违章冒险作业”对“冒险组织作业”二分（《法释〔2015〕22号》第1至5条 × 《法释〔2022〕19号》第1、2条） -/

/-- 《法释〔2015〕22号》第1至4条与《法释〔2022〕19号》第2条界定的七类生产作业与事故报告主体角色。 -/
@[legal_model, legal_non_action] inductive ProductionSubjectRole where
  | organizingManagingResponsiblePerson
  | managementPersonnel
  | actualController
  | investor
  | safetyFacilityMaintenanceStaff
  | otherReportingDutyPersonnel
  | directOperationWorker
  deriving DecidableEq, Repr

@[legal_model] def productionSubjectRoles :
    LegalModel (List ProductionSubjectRole) :=
  ⟨{ source := ⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
        "2015-12-16", 1, "1"⟩,
        "刑法第一百三十四条第一款规定的犯罪主体，包括对生产、作业负有组织、指挥或者管理职责的负责人、管理人员、实际控制人、投资人等人员，以及直接从事生产、作业的人员。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 2, "1"⟩,
          "刑法第一百三十四条第二款规定的犯罪主体，包括对生产、作业负有组织、指挥或者管理职责的负责人、管理人员、实际控制人、投资人等人员。"⟩,
        .relatedProvision, "第134条第2款主体严格限于负有组织、指挥或管理职责的负责人、管理人员、实际控制人、投资人等人员。"⟩,
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 3, "1"⟩,
          "刑法第一百三十五条规定的“直接负责的主管人员和其他直接责任人员”，是指对安全生产设施或者安全生产条件不符合国家规定负有直接责任的生产经营单位负责人、管理人员、实际控制人、投资人，以及其他对安全生产设施或者安全生产条件负有管理、维护职责的人员。"⟩,
        .relatedProvision, "第135条涵盖负责人、管理人员、实际控制人、投资人及对安全设施或条件负有管理、维护职责的人员。"⟩,
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 4, "1"⟩,
          "刑法第一百三十九条之一规定的“负有报告职责的人员”，是指负有组织、指挥或者管理职责的负责人、管理人员、实际控制人、投资人，以及其他负有报告职责的人员。"⟩,
        .relatedProvision, "第139条之一涵盖负有组织、指挥或管理职责的四类人员及其他负有报告职责的人员。"⟩]
     methods := [.literal, .systematic]
     conclusion := "危害生产安全刑事司法解释区分四类组织指挥管理与实控投资主体、安全设施管理维护人员、其他负有报告职责人员及直接从事生产作业的一线人员。"
     scopeNote := "实际控制人与投资人须对生产、作业负有组织、指挥、管理职责或对安全设施条件负有直接责任。" },
   [.organizingManagingResponsiblePerson,
    .managementPersonnel,
    .actualController,
    .investor,
    .safetyFacilityMaintenanceStaff,
    .otherReportingDutyPersonnel,
    .directOperationWorker]⟩

@[legal_model] def productionSubjectRoleTerms :
    LegalModel.EnumerationMapping productionSubjectRoles :=
  { entries := [
      ("负责人", [.organizingManagingResponsiblePerson]),
      ("管理人员", [.managementPersonnel]),
      ("实际控制人", [.actualController]),
      ("投资人", [.investor]),
      ("负有管理、维护职责的人员", [.safetyFacilityMaintenanceStaff]),
      ("其他负有报告职责的人员", [.otherReportingDutyPersonnel]),
      ("直接从事生产、作业的人员", [.directOperationWorker])] }

/-- 第137条工程重大安全事故罪明文列举的四类参建责任单位。 -/
@[legal_model, legal_non_action] inductive EngineeringUnitKind where
  | constructionOwnerUnit
  | designUnit
  | buildingContractorUnit
  | engineeringSupervisionUnit
  deriving DecidableEq, Repr

@[legal_model] def engineeringUnitKinds :
    LegalModel (List EngineeringUnitKind) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 137 "1"
        "建设单位、设计单位、施工单位、工程监理单位违反国家规定，降低工程质量标准，造成重大安全事故的，对直接责任人员，处五年以下有期徒刑或者拘役，并处罚金；后果特别严重的，处五年以上十年以下有期徒刑，并处罚金。"
     methods := [.literal]
     conclusion := "第137条犯罪主体所属单位限于建设单位、设计单位、施工单位、工程监理单位四类法定工程主体（追究直接责任人员刑事责任）。"
     scopeNote := "安全评价等中介组织出具虚假证明文件或者重大失实的，依第229条及《法释〔2022〕19号》第6至9条处理。" },
   [.constructionOwnerUnit,
    .designUnit,
    .buildingContractorUnit,
    .engineeringSupervisionUnit]⟩

@[legal_model] def engineeringUnitKindTerms :
    LegalModel.EnumerationMapping engineeringUnitKinds :=
  { entries := [
      ("建设单位", [.constructionOwnerUnit]),
      ("设计单位", [.designUnit]),
      ("施工单位", [.buildingContractorUnit]),
      ("工程监理单位", [.engineeringSupervisionUnit])] }

/-- 《法释〔2015〕22号》第2条界定的组织、指挥、管理及实控投资领导层角色判定：第134条第2款唯一适格主体范围。 -/
@[legal_model] def isSupervisoryOrControllerRole :
    LegalModel (ProductionSubjectRole → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
        "2015-12-16", 2, "1"⟩,
        "刑法第一百三十四条第二款规定的犯罪主体，包括对生产、作业负有组织、指挥或者管理职责的负责人、管理人员、实际控制人、投资人等人员。"⟩
     supporting := [
       ⟨productionSubjectRoles.reading.source, .relatedProvision,
        "对比第1条：第134条第1款另包含直接从事生产、作业的人员，而第2条将其排除出第134条第2款主体。"⟩]
     methods := [.literal, .systematic]
     conclusion := "唯有对生产、作业负有组织、指挥或者管理职责的负责人、管理人员、实际控制人、投资人四类角色属于组织指挥管理控制主体。"
     scopeNote := "直接从事生产、作业的一线人员及仅承担具体设施维护或单纯信息报告的人员不具备强令、冒险组织他人作业的领导管理主体资格。" },
   fun
   | .organizingManagingResponsiblePerson => true
   | .managementPersonnel => true
   | .actualController => true
   | .investor => true
   | .safetyFacilityMaintenanceStaff => false
   | .otherReportingDutyPersonnel => false
   | .directOperationWorker => false⟩

/-- 《法释〔2015〕22号》第1至4条与《法释〔2022〕19号》第2条：各罪名对应的自然人主体角色适格矩阵。 -/
@[legal_model] def subjectEligibleForOffence :
    LegalModel (ProductionSafetyOffence → ProductionSubjectRole → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
        "2022-12-19", 2, "1"⟩,
        "刑法第一百三十四条之一规定的犯罪主体，包括对生产、作业负有组织、指挥或者管理职责的负责人、管理人员、实际控制人、投资人等人员，以及直接从事生产、作业的人员。"⟩
     supporting := [
       ⟨productionSubjectRoles.reading.source, .relatedProvision,
        "《法释〔2015〕22号》第1条：第134条第1款主体涵盖四类组织指挥管理实控投资人员及直接从事生产、作业的人员。"⟩,
       ⟨isSupervisoryOrControllerRole.reading.source, .relatedProvision,
        "《法释〔2015〕22号》第2条：第134条第2款主体严格限于四类组织指挥管理实控投资人员。"⟩,
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 3, "1"⟩,
          "刑法第一百三十五条规定的“直接负责的主管人员和其他直接责任人员”，是指对安全生产设施或者安全生产条件不符合国家规定负有直接责任的生产经营单位负责人、管理人员、实际控制人、投资人，以及其他对安全生产设施或者安全生产条件负有管理、维护职责的人员。"⟩,
        .relatedProvision, "《法释〔2015〕22号》第3条：第135条（及同构特殊主体第135条之一）涵盖四类主管实控投资人员与安全设施条件管理维护人员。"⟩,
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 4, "1"⟩,
          "刑法第一百三十九条之一规定的“负有报告职责的人员”，是指负有组织、指挥或者管理职责的负责人、管理人员、实际控制人、投资人，以及其他负有报告职责的人员。"⟩,
        .relatedProvision, "《法释〔2015〕22号》第4条：第139条之一正犯主体限于四类组织指挥管理实控投资人员与其他负有报告职责的人员。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第134条第1款与第134条之一覆盖四类组织管理控制人员及一线直接作业人员；第134条第2款仅限四类组织管理控制人员；第135条及第135条之一限于四类主管人员与安全设施管理维护人员；第139条之一正犯限于四类组织管理控制人员与其他负有报告职责人员；第136至139条覆盖生产作业及安全设施直接责任人员（排除单纯事后报告人员）。"
     scopeNote := "无报告职责人员在事故发生后与负有报告职责人员串通不报、谎报的，依《法释〔2015〕22号》第9条按共犯另行核定。" },
   fun off role =>
     match off with
     | .majorLiabilityAccident134Para1 | .dangerousOperations134_1 =>
       isSupervisoryOrControllerRole.expected role || role == .directOperationWorker
     | .forcedOrRecklessOrg134Para2 =>
       isSupervisoryOrControllerRole.expected role
     | .majorLaborSafety135 | .largeMassEvent135_1 =>
       isSupervisoryOrControllerRole.expected role || role == .safetyFacilityMaintenanceStaff
     | .nonReportingFalseReporting139_1 =>
       isSupervisoryOrControllerRole.expected role || role == .otherReportingDutyPersonnel
     | .dangerousArticles136 | .engineeringQuality137 | .educationalFacilities138 | .fireSafetyLiability139 =>
       isSupervisoryOrControllerRole.expected role ||
         role == .safetyFacilityMaintenanceStaff ||
         role == .directOperationWorker⟩

/-- 第134条第2款《刑法修正案（十一）》修正后并列的两类客观行为形态（《法释〔2022〕19号》第1条）。 -/
@[legal_model, legal_non_action] inductive Art134Para2ConductModality where
  | forcedRiskyOperation
  | recklessOrganizedOperation
  deriving DecidableEq, Repr

@[legal_model] def art134Para2ConductModalities :
    LegalModel (List Art134Para2ConductModality) :=
  ⟨{ source := ⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
        "2022-12-19", 1, "1"⟩,
        "明知存在事故隐患，继续作业存在危险，仍然违反有关安全管理的规定，有下列情形之一的，属于刑法第一百三十四条第二款规定的“强令他人违章冒险作业”：\n（一）以威逼、胁迫、恐吓等手段，强制他人违章作业的；\n（二）利用组织、指挥、管理职权，强制他人违章作业的；\n（三）其他强令他人违章冒险作业的情形。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
          "2022-12-19", 1, "2"⟩,
          "明知存在重大事故隐患，仍然违反有关安全管理的规定，不排除或者故意掩盖重大事故隐患，组织他人作业的，属于刑法第一百三十四条第二款规定的“冒险组织作业”。"⟩,
        .relatedProvision, "第1条第2款独立界定明知存在重大事故隐患而不排除或故意掩盖仍组织他人作业的“冒险组织作业”。"⟩]
     methods := [.literal, .systematic]
     conclusion := "《法释〔2022〕19号》第1条将第134条第2款行为精确二分为强制违章型的“强令他人违章冒险作业”与重大隐患不排除/掩盖型的“冒险组织作业”。"
     scopeNote := "依《法释〔2022〕19号》第12条，此前《法释〔2015〕22号》第5条将故意掩盖隐患归入强令违章的旧表述与本解释不一致的，以本解释二分规则为准。" },
   [.forcedRiskyOperation, .recklessOrganizedOperation]⟩

@[legal_model] def art134Para2ConductModalityTerms :
    LegalModel.EnumerationMapping art134Para2ConductModalities :=
  { entries := [
      ("强令他人违章冒险作业", [.forcedRiskyOperation]),
      ("冒险组织作业", [.recklessOrganizedOperation])] }

/-- 第134条第2款强令或冒险组织他人违章冒险作业事实记录。 -/
@[legal_model] structure Art134Para2Facts where
  role : ProductionSubjectRole
  violatesSafetyManagementRules : FactStatus
  knowsAccidentHazard : FactStatus
  continuingOperationDangerous : FactStatus
  coercesByThreatOrIntimidation : FactStatus
  compelsByManagementAuthority : FactStatus
  otherForcedRiskyOperation : FactStatus
  knowsMajorAccidentHazard : FactStatus
  refusesToEliminateMajorHazard : FactStatus
  intentionallyConcealsMajorHazard : FactStatus
  organizesOthersToOperate : FactStatus

/-- 《法释〔2022〕19号》第1条第1款：“强令他人违章冒险作业”三值要件判定（一般事故隐患即可，但须具备威逼胁迫、利用管理职权强制或其他强令手段之一）。 -/
@[legal_model] def qualifiesForcedRiskyOperation :
    LegalModel (Art134Para2Facts → FactStatus) :=
  ⟨{ source := art134Para2ConductModalities.reading.source
     supporting := [
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 5, "1"⟩,
          "明知存在事故隐患、继续作业存在危险，仍然违反有关安全管理的规定，实施下列行为之一的，应当认定为刑法第一百三十四条第二款规定的“强令他人违章冒险作业”：\n（一）利用组织、指挥、管理职权，强制他人违章作业的；\n（二）采取威逼、胁迫、恐吓等手段，强制他人违章作业的；\n（三）故意掩盖事故隐患，组织他人违章作业的；\n（四）其他强令他人违章作业的行为。"⟩,
        .historicalText, "《刑法修正案（十一）》增设“冒险组织作业”前之旧规定，现由《法释〔2022〕19号》第1条与第12条更新重划。"⟩,
       ⟨⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
          "2022-12-19", 12, "1"⟩,
          "本解释自2022年12月19日起施行。最高人民法院、最高人民检察院此前发布的司法解释与本解释不一致的，以本解释为准。"⟩,
        .relatedProvision, "新旧司法解释冲突时以《法释〔2022〕19号》为准。"⟩]
     methods := [.literal, .systematic]
     conclusion := "明知存在事故隐患、继续作业存在危险，仍违反有关安全管理规定，并以威逼胁迫恐吓、利用组织指挥管理职权强制或其他强令手段强制他人违章作业的，构成强令他人违章冒险作业。"
     scopeNote := "主体须同时具备《法释〔2015〕22号》第2条规定的组织、指挥、管理职责身份，由完整构成要件模型统一联锁。"
     externalFacts := ["行为人对事故隐患及继续作业危险性的明知状态，以及是否存在威逼胁迫或职权强制行为。"] },
   fun f =>
     f.knowsAccidentHazard.and
       (f.continuingOperationDangerous.and
         (f.violatesSafetyManagementRules.and
           (f.coercesByThreatOrIntimidation.or
             (f.compelsByManagementAuthority.or f.otherForcedRiskyOperation))))⟩

/-- 《法释〔2022〕19号》第1条第2款与第4条第1款：“冒险组织作业”三值要件判定（无须强制威逼，但须明知存在重大事故隐患且不排除或故意掩盖仍组织他人作业）。 -/
@[legal_model] def qualifiesRecklessOrganizedOperation :
    LegalModel (Art134Para2Facts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
        "2022-12-19", 1, "2"⟩,
        "明知存在重大事故隐患，仍然违反有关安全管理的规定，不排除或者故意掩盖重大事故隐患，组织他人作业的，属于刑法第一百三十四条第二款规定的“冒险组织作业”。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
          "2022-12-19", 4, "1"⟩,
          "刑法第一百三十四条第二款和第一百三十四条之一第二项规定的“重大事故隐患”，依照法律、行政法规、部门规章、强制性标准以及有关行政规范性文件进行认定。"⟩,
        .relatedProvision, "“重大事故隐患”须依法律、行政法规、部门规章、强制性标准及有关行政规范性文件认定，不同于一般事故隐患。"⟩,
       ⟨⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
          "2022-12-19", 4, "3"⟩,
          "对于是否属于“重大事故隐患”或者“危险物品”难以确定的，可以依据司法鉴定机构出具的鉴定意见、地市级以上负有安全生产监督管理职责的部门或者其指定的机构出具的意见，结合其他证据综合审查，依法作出认定。"⟩,
        .relatedProvision, "重大事故隐患难以确定时的专业鉴定与地市级以上安监部门意见综合审查程序。"⟩]
     methods := [.literal, .systematic]
     conclusion := "明知存在法定标准的重大事故隐患，仍然违反安全管理规定，不排除或者故意掩盖该重大事故隐患并组织他人作业的，构成冒险组织作业。"
     scopeNote := "若隐患仅属未达重大事故隐患标准的一般事故隐患且无威逼胁迫或职权强制行为，不成立本款冒险组织作业。"
     externalFacts := ["涉案隐患是否达到法定“重大事故隐患”标准，以及行为人是否明知且不排除或故意掩盖并组织作业。"] },
   fun f =>
     f.knowsMajorAccidentHazard.and
       (f.violatesSafetyManagementRules.and
         ((f.refusesToEliminateMajorHazard.or f.intentionallyConcealsMajorHazard).and
           f.organizesOthersToOperate))⟩

/-- 第134条第2款行为与主体双重适格模型（联锁《法释〔2015〕22号》第2条特殊领导管理主体与《法释〔2022〕19号》第1条两类行为形态）。 -/
@[legal_model] def qualifiesArt134Para2ConductAndSubject :
    LegalModel (Art134Para2Facts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 134 "2"
        "强令他人违章冒险作业，或者明知存在重大事故隐患而不排除，仍冒险组织作业，因而发生重大伤亡事故或者造成其他严重后果的，处五年以下有期徒刑或者拘役；情节特别恶劣的，处五年以上有期徒刑。"
     supporting := [
       ⟨isSupervisoryOrControllerRole.reading.source, .relatedProvision,
        "《法释〔2015〕22号》第2条限定犯罪主体为负有组织、指挥或者管理职责的四类人员。"⟩,
       ⟨art134Para2ConductModalities.reading.source, .relatedProvision,
        "《法释〔2022〕19号》第1条第1款强令他人违章冒险作业要件。"⟩,
       ⟨qualifiesRecklessOrganizedOperation.reading.source, .relatedProvision,
        "《法释〔2022〕19号》第1条第2款冒险组织作业要件。"⟩]
     methods := [.literal, .systematic]
     conclusion := "行为人须属于负有组织、指挥或者管理职责的负责人、管理人员、实际控制人或投资人，且满足强令他人违章冒险作业或者冒险组织作业之一，方具备第134条第2款主体与行为要件。"
     scopeNote := "事故伤亡与直接经济损失结果要件由《法释〔2015〕22号》第6、7条伤亡损失阶梯另行联锁。"
     externalFacts := ["行为人职责角色与强令或冒险组织作业事实。"] },
   fun f =>
     (FactStatus.ofBool (isSupervisoryOrControllerRole.expected f.role)).and
       ((qualifiesForcedRiskyOperation.expected f).or
         (qualifiesRecklessOrganizedOperation.expected f))⟩

theorem subjectEligibility_directWorker_vs_supervisors_asymmetry (role : ProductionSubjectRole) :
    subjectEligibleForOffence.expected .majorLiabilityAccident134Para1 .directOperationWorker = true ∧
    subjectEligibleForOffence.expected .dangerousOperations134_1 .directOperationWorker = true ∧
    subjectEligibleForOffence.expected .forcedOrRecklessOrg134Para2 .directOperationWorker = false ∧
    subjectEligibleForOffence.expected .majorLaborSafety135 .directOperationWorker = false ∧
    subjectEligibleForOffence.expected .largeMassEvent135_1 .directOperationWorker = false ∧
    subjectEligibleForOffence.expected .nonReportingFalseReporting139_1 .directOperationWorker = false ∧
    (subjectEligibleForOffence.expected .forcedOrRecklessOrg134Para2 role = true ↔
      role = .organizingManagingResponsiblePerson ∨
      role = .managementPersonnel ∨
      role = .actualController ∨
      role = .investor) ∧
    (isSupervisoryOrControllerRole.expected role = true →
      subjectEligibleForOffence.expected .majorLiabilityAccident134Para1 role = true ∧
      subjectEligibleForOffence.expected .forcedOrRecklessOrg134Para2 role = true ∧
      subjectEligibleForOffence.expected .dangerousOperations134_1 role = true ∧
      subjectEligibleForOffence.expected .majorLaborSafety135 role = true ∧
      subjectEligibleForOffence.expected .nonReportingFalseReporting139_1 role = true) := by
  cases role <;> decide

theorem art135_and_art139_1_specializedRole_partition :
    subjectEligibleForOffence.expected .majorLaborSafety135 .safetyFacilityMaintenanceStaff = true ∧
    subjectEligibleForOffence.expected .largeMassEvent135_1 .safetyFacilityMaintenanceStaff = true ∧
    subjectEligibleForOffence.expected .forcedOrRecklessOrg134Para2 .safetyFacilityMaintenanceStaff = false ∧
    subjectEligibleForOffence.expected .majorLiabilityAccident134Para1 .safetyFacilityMaintenanceStaff = false ∧
    subjectEligibleForOffence.expected .nonReportingFalseReporting139_1 .safetyFacilityMaintenanceStaff = false ∧
    subjectEligibleForOffence.expected .nonReportingFalseReporting139_1 .otherReportingDutyPersonnel = true ∧
    subjectEligibleForOffence.expected .forcedOrRecklessOrg134Para2 .otherReportingDutyPersonnel = false ∧
    subjectEligibleForOffence.expected .majorLaborSafety135 .otherReportingDutyPersonnel = false ∧
    subjectEligibleForOffence.expected .dangerousArticles136 .otherReportingDutyPersonnel = false ∧
    subjectEligibleForOffence.expected .engineeringQuality137 .otherReportingDutyPersonnel = false ∧
    subjectEligibleForOffence.expected .educationalFacilities138 .otherReportingDutyPersonnel = false ∧
    subjectEligibleForOffence.expected .fireSafetyLiability139 .otherReportingDutyPersonnel = false ∧
    subjectEligibleForOffence.expected .dangerousArticles136 .directOperationWorker = true ∧
    subjectEligibleForOffence.expected .engineeringQuality137 .directOperationWorker = true ∧
    subjectEligibleForOffence.expected .educationalFacilities138 .safetyFacilityMaintenanceStaff = true ∧
    subjectEligibleForOffence.expected .fireSafetyLiability139 .safetyFacilityMaintenanceStaff = true := by
  decide

/-- 提取第134条第2款已确证成立的行为形态列表（强令他人违章冒险作业、冒险组织作业或二者竞合）。 -/
@[legal_model] def classifyArt134Para2Modalities :
    LegalModel (Art134Para2Facts → List Art134Para2ConductModality) :=
  ⟨{ source := ⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
        "2022-12-19", 4, "1"⟩,
        "刑法第一百三十四条第二款和第一百三十四条之一第二项规定的“重大事故隐患”，依照法律、行政法规、部门规章、强制性标准以及有关行政规范性文件进行认定。"⟩
     supporting := [
       ⟨art134Para2ConductModalities.reading.source, .relatedProvision,
        "《法释〔2022〕19号》第1条第1款强令他人违章冒险作业。"⟩,
       ⟨qualifiesRecklessOrganizedOperation.reading.source, .relatedProvision,
        "《法释〔2022〕19号》第1条第2款冒险组织作业。"⟩]
     methods := [.literal, .systematic]
     conclusion := "仅在领导管理主体身份成立时，按各形态三值确证状态输出成立的第134条第2款行为形态列表。"
     scopeNote := "未确证（否定或待查）的形态不列入已确证行为列表。" },
   fun f =>
     if isSupervisoryOrControllerRole.expected f.role then
       (if qualifiesForcedRiskyOperation.expected f == .established then [.forcedRiskyOperation] else []) ++
       (if qualifiesRecklessOrganizedOperation.expected f == .established then [.recklessOrganizedOperation] else [])
     else []⟩

theorem fashi2022Art1_forcedRiskyOperation_vs_recklessOrganization_iff (f : Art134Para2Facts) :
    (qualifiesForcedRiskyOperation.expected f = .established ↔
      f.knowsAccidentHazard = .established ∧
      f.continuingOperationDangerous = .established ∧
      f.violatesSafetyManagementRules = .established ∧
      (f.coercesByThreatOrIntimidation = .established ∨
       f.compelsByManagementAuthority = .established ∨
       f.otherForcedRiskyOperation = .established)) ∧
    (qualifiesRecklessOrganizedOperation.expected f = .established ↔
      f.knowsMajorAccidentHazard = .established ∧
      f.violatesSafetyManagementRules = .established ∧
      (f.refusesToEliminateMajorHazard = .established ∨
       f.intentionallyConcealsMajorHazard = .established) ∧
      f.organizesOthersToOperate = .established) ∧
    (qualifiesArt134Para2ConductAndSubject.expected f = .established ↔
      isSupervisoryOrControllerRole.expected f.role = true ∧
      (qualifiesForcedRiskyOperation.expected f = .established ∨
       qualifiesRecklessOrganizedOperation.expected f = .established)) ∧
    (.forcedRiskyOperation ∈ classifyArt134Para2Modalities.expected f ↔
      isSupervisoryOrControllerRole.expected f.role = true ∧
      qualifiesForcedRiskyOperation.expected f = .established) ∧
    (.recklessOrganizedOperation ∈ classifyArt134Para2Modalities.expected f ↔
      isSupervisoryOrControllerRole.expected f.role = true ∧
      qualifiesRecklessOrganizedOperation.expected f = .established) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · dsimp only [qualifiesForcedRiskyOperation]
    simp only [FactStatus.and_eq_established_iff, or_established_iff]
  · dsimp only [qualifiesRecklessOrganizedOperation]
    simp only [FactStatus.and_eq_established_iff, or_established_iff]
  · dsimp only [qualifiesArt134Para2ConductAndSubject]
    rw [FactStatus.and_eq_established_iff, or_established_iff]
    cases isSupervisoryOrControllerRole.expected f.role <;> simp [FactStatus.ofBool]
  · let r := isSupervisoryOrControllerRole.expected f.role
    let qF := qualifiesForcedRiskyOperation.expected f
    let qR := qualifiesRecklessOrganizedOperation.expected f
    change Art134Para2ConductModality.forcedRiskyOperation ∈
      (if r then
        (if qF == .established then [Art134Para2ConductModality.forcedRiskyOperation] else []) ++
        (if qR == .established then [Art134Para2ConductModality.recklessOrganizedOperation] else [])
       else []) ↔ r = true ∧ qF = .established
    cases r <;> cases qF <;> cases qR <;> decide
  · let r := isSupervisoryOrControllerRole.expected f.role
    let qF := qualifiesForcedRiskyOperation.expected f
    let qR := qualifiesRecklessOrganizedOperation.expected f
    change Art134Para2ConductModality.recklessOrganizedOperation ∈
      (if r then
        (if qF == .established then [Art134Para2ConductModality.forcedRiskyOperation] else []) ++
        (if qR == .established then [Art134Para2ConductModality.recklessOrganizedOperation] else [])
       else []) ↔ r = true ∧ qR = .established
    cases r <;> cases qF <;> cases qR <;> decide

theorem art134Para2_modality_separation_ordinaryHazard_noCoercion_excluded (f : Art134Para2Facts) :
    (f.coercesByThreatOrIntimidation = .negated →
      f.compelsByManagementAuthority = .negated →
      f.otherForcedRiskyOperation = .negated →
      f.knowsMajorAccidentHazard = .negated →
      qualifiesArt134Para2ConductAndSubject.expected f = .negated) ∧
    (f.role = .directOperationWorker →
      qualifiesArt134Para2ConductAndSubject.expected f = .negated) := by
  constructor
  · intro h1 h2 h3 hMaj
    dsimp only [qualifiesArt134Para2ConductAndSubject, qualifiesForcedRiskyOperation,
      qualifiesRecklessOrganizedOperation]
    rw [and_negated_iff]
    right
    rw [or_negated_iff]
    constructor
    · simp only [and_negated_iff, or_negated_iff]
      right; right; right; exact ⟨h1, h2, h3⟩
    · simp only [and_negated_iff]
      left; exact hMaj
  · intro hWorker
    dsimp only [qualifiesArt134Para2ConductAndSubject]
    rw [hWorker]
    rfl

/-! ## 三、伤亡与直接经济损失分值阶梯、第134条第2款五年以上起刑跳升及第135至139条门禁（《法释〔2015〕22号》第6、7条） -/

/-- 《法释〔2015〕22号》第6、7条界定的两级安全事故后果严重程度档位。 -/
@[legal_model, legal_non_action] inductive AccidentSeverityTier where
  | basicSeriousConsequence
  | aggravatedEspeciallyEgregious
  deriving DecidableEq, Repr

@[legal_model] def accidentSeverityTiers :
    LegalModel (List AccidentSeverityTier) :=
  ⟨{ source := ⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
        "2015-12-16", 6, "1"⟩,
        "实施刑法第一百三十二条、第一百三十四条第一款、第一百三十五条、第一百三十五条之一、第一百三十六条、第一百三十九条规定的行为，因而发生安全事故，具有下列情形之一的，应当认定为“造成严重后果”或者“发生重大伤亡事故或者造成其他严重后果”，对相关责任人员，处三年以下有期徒刑或者拘役：\n（一）造成死亡一人以上，或者重伤三人以上的；\n（二）造成直接经济损失一百万元以上的；\n（三）其他造成严重后果或者重大安全事故的情形。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 7, "1"⟩,
          "实施刑法第一百三十二条、第一百三十四条第一款、第一百三十五条、第一百三十五条之一、第一百三十六条、第一百三十九条规定的行为，因而发生安全事故，具有下列情形之一的，对相关责任人员，处三年以上七年以下有期徒刑：\n（一）造成死亡三人以上或者重伤十人以上，负事故主要责任的；\n（二）造成直接经济损失五百万元以上，负事故主要责任的；\n（三）其他造成特别严重后果、情节特别恶劣或者后果特别严重的情形。"⟩,
        .relatedProvision, "第7条第1款界定升格加重档（情节特别恶劣或后果特别严重）。"⟩]
     methods := [.literal, .systematic]
     conclusion := "危害生产安全实害犯分设基本入罪档（重大伤亡事故或造成严重后果）与加重升格档（情节特别恶劣或后果特别严重）两级结果阶梯。"
     scopeNote := "未达基本入罪档但具备第134条之一三类高度危险作业行为及现实危险的，转入危险作业罪核验。" },
   [.basicSeriousConsequence, .aggravatedEspeciallyEgregious]⟩

@[legal_model] def accidentSeverityTierTerms :
    LegalModel.EnumerationMapping accidentSeverityTiers :=
  { entries := [
      ("造成严重后果", [.basicSeriousConsequence]),
      ("情节特别恶劣", [.aggravatedEspeciallyEgregious])] }

/-- 安全事故伤亡人数与直接经济损失（单位：分，`1 元 = 100 分`，`100 万元 = 100_000_000 分`，`500 万元 = 500_000_000 分`）及事故责任事实。 -/
@[legal_model] structure AccidentConsequenceFacts where
  deaths : Nat
  seriousInjuries : Nat
  directLossFen : Nat
  bearsPrimaryResponsibility : FactStatus
  otherSeriousConsequence : FactStatus
  otherEspeciallyEgregious : FactStatus
  adverseSocialImpact : FactStatus

/-- 《法释〔2015〕22号》第6条第1至3款：第134条（第1、2款）、第135条、第135条之一、第136条、第137条、第139条通用基本入罪结果门槛。 -/
@[legal_model] def qualifiesStandardBasicConsequence :
    LegalModel (AccidentConsequenceFacts → FactStatus) :=
  ⟨{ source := accidentSeverityTiers.reading.source
     supporting := [
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 6, "2"⟩,
          "实施刑法第一百三十四条第二款规定的行为，因而发生安全事故，具有本条第一款规定情形的，应当认定为“发生重大伤亡事故或者造成其他严重后果”，对相关责任人员，处五年以下有期徒刑或者拘役。"⟩,
        .relatedProvision, "第134条第2款基本入罪结果标准复用第6条第1款三项情形。"⟩,
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 6, "3"⟩,
          "实施刑法第一百三十七条规定的行为，因而发生安全事故，具有本条第一款规定情形的，应当认定为“造成重大安全事故”，对相关责任人员，处五年以下有期徒刑或者拘役，并处罚金。"⟩,
        .relatedProvision, "第137条基本入罪结果标准复用第6条第1款三项情形。"⟩]
     methods := [.literal, .systematic]
     conclusion := "造成死亡1人以上、重伤3人以上、直接经济损失100万元（100,000,000分）以上或者其他严重后果情形之一的，满足通用基本入罪结果要件。"
     scopeNote := "第138条教育设施重大安全事故罪受第6条第4款特别限定（仅认第1款第1项人身伤亡），不适用纯直接经济损失入罪。"
     externalFacts := ["事故死亡人数、重伤人数、直接经济损失分值及是否存在其他严重后果。"] },
   fun c =>
     (FactStatus.ofBool
       (decide (1 ≤ c.deaths ∨ 3 ≤ c.seriousInjuries ∨ 100_000_000 ≤ c.directLossFen))).or
       c.otherSeriousConsequence⟩

/-- 《法释〔2015〕22号》第7条第1至3款：第134条（第1、2款）、第135条、第135条之一、第136条、第137条、第139条通用加重档门槛（量化指标须同时负事故主要责任）。 -/
@[legal_model] def qualifiesStandardAggravatedConsequence :
    LegalModel (AccidentConsequenceFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
        "2015-12-16", 7, "1"⟩,
        "实施刑法第一百三十二条、第一百三十四条第一款、第一百三十五条、第一百三十五条之一、第一百三十六条、第一百三十九条规定的行为，因而发生安全事故，具有下列情形之一的，对相关责任人员，处三年以上七年以下有期徒刑：\n（一）造成死亡三人以上或者重伤十人以上，负事故主要责任的；\n（二）造成直接经济损失五百万元以上，负事故主要责任的；\n（三）其他造成特别严重后果、情节特别恶劣或者后果特别严重的情形。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 7, "2"⟩,
          "实施刑法第一百三十四条第二款规定的行为，因而发生安全事故，具有本条第一款规定情形的，对相关责任人员，处五年以上有期徒刑。"⟩,
        .relatedProvision, "第134条第2款加重档复用第7条第1款标准，法定刑升至五年以上有期徒刑。"⟩,
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 7, "3"⟩,
          "实施刑法第一百三十七条规定的行为，因而发生安全事故，具有本条第一款规定情形的，对直接责任人员，处五年以上十年以下有期徒刑，并处罚金。"⟩,
        .relatedProvision, "第137条加重档复用第7条第1款标准，法定刑升至五至十年有期徒刑并处罚金。"⟩]
     methods := [.literal, .systematic]
     conclusion := "死亡3人以上、重伤10人以上或者直接经济损失500万元（500,000,000分）以上且负事故主要责任的，或者具备其他特别恶劣/特别严重情形的，满足通用加重升格要件。"
     scopeNote := "第7条第1款第1、2项均明文附加“负事故主要责任”要件；虽达3死/10重伤/500万元但不负事故主要责任且无第3项其他特别恶劣情节的，仅落入基本档。"
     externalFacts := ["事故伤亡与直接经济损失分值、行为人是否负事故主要责任及其他特别恶劣情节。"] },
   fun c =>
     ((FactStatus.ofBool
       (decide (3 ≤ c.deaths ∨ 10 ≤ c.seriousInjuries ∨ 500_000_000 ≤ c.directLossFen))).and
       c.bearsPrimaryResponsibility).or
       c.otherEspeciallyEgregious⟩

/-- 《法释〔2015〕22号》第6条第4款：第138条教育设施重大安全事故罪基本入罪门槛（严格限于第6条第1款第1项“死亡1人以上或者重伤3人以上”人身伤亡）。 -/
@[legal_model] def qualifiesArt138BasicConsequence :
    LegalModel (AccidentConsequenceFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
        "2015-12-16", 6, "4"⟩,
        "实施刑法第一百三十八条规定的行为，因而发生安全事故，具有本条第一款第一项规定情形的，应当认定为“发生重大伤亡事故”，对相关责任人员，处三年以下有期徒刑或者拘役。"⟩
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 138 "1"
        "明知校舍或者教育教学设施有危险，而不采取措施或者不及时报告，致使发生重大伤亡事故的，对直接责任人员，处三年以下有期徒刑或者拘役；后果特别严重的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "刑法第138条仅规定“致使发生重大伤亡事故”，未写“或者造成其他严重后果”。"⟩,
       ⟨accidentSeverityTiers.reading.source, .relatedProvision,
        "第6条第1款第1项为“造成死亡一人以上，或者重伤三人以上的”。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第138条基本入罪结果严格要求造成死亡1人以上或者重伤3人以上；无人员达标伤亡的纯直接经济损失不构成第138条犯罪。"
     scopeNote := "校舍倒塌未致死或未致3人以上重伤但涉及工程质量犯罪的，可另核第137条工程重大安全事故罪。"
     externalFacts := ["校舍或教育教学设施事故造成的死亡人数与重伤人数。"] },
   fun c =>
     FactStatus.ofBool (decide (1 ≤ c.deaths ∨ 3 ≤ c.seriousInjuries))⟩

/-- 《法释〔2015〕22号》第7条第4款：第138条教育设施重大安全事故罪加重档（三至七年）门槛。 -/
@[legal_model] def qualifiesArt138AggravatedConsequence :
    LegalModel (AccidentConsequenceFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
        "2015-12-16", 7, "4"⟩,
        "实施刑法第一百三十八条规定的行为，因而发生安全事故，具有下列情形之一的，对相关责任人员，处三年以上七年以下有期徒刑：\n（一）造成死亡三人以上或者重伤十人以上，负事故主要责任的；\n（二）具有本解释第六条第一款第一项规定情形，同时造成直接经济损失五百万元以上并负事故主要责任的，或者同时造成恶劣社会影响的。"⟩
     supporting := [
       ⟨qualifiesArt138BasicConsequence.reading.source, .relatedProvision,
        "第7条第4款第2项仍以具有第6条第1款第1项人身伤亡情形（1死或3重伤）为必要前提。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第138条升格为三至七年有期徒刑须满足：（1）3死或10重伤且负主要责任；或（2）已达1死或3重伤基本伤亡，且同时造成500万元以上直接经济损失并负主要责任，或同时造成恶劣社会影响。"
     scopeNote := "若无1死且重伤不足3人，即便直接经济损失达500万元以上且负主要责任，亦不满足第138条任一档位。"
     externalFacts := ["教育设施事故伤亡人数、直接经济损失分值、主要责任认定及是否造成恶劣社会影响。"] },
   fun c =>
     ((FactStatus.ofBool (decide (3 ≤ c.deaths ∨ 10 ≤ c.seriousInjuries))).and
       c.bearsPrimaryResponsibility).or
       ((FactStatus.ofBool (decide (1 ≤ c.deaths ∨ 3 ≤ c.seriousInjuries))).and
         (((FactStatus.ofBool (decide (500_000_000 ≤ c.directLossFen))).and
           c.bearsPrimaryResponsibility).or c.adverseSocialImpact))⟩

/-- 《法释〔2015〕22号》第6条第1至3款与第7条第1至3款：对通用生产安全事故事实归入最高已确证严重程度档位（加重档优先于基本档）。 -/
@[legal_model] def evaluateStandardAccidentTier :
    LegalModel (AccidentConsequenceFacts → Option AccidentSeverityTier) :=
  ⟨{ source := ⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
        "2015-12-16", 6, "2"⟩,
        "实施刑法第一百三十四条第二款规定的行为，因而发生安全事故，具有本条第一款规定情形的，应当认定为“发生重大伤亡事故或者造成其他严重后果”，对相关责任人员，处五年以下有期徒刑或者拘役。"⟩
     supporting := [
       ⟨accidentSeverityTiers.reading.source, .relatedProvision,
        "第6条第1款通用基本入罪档情形。"⟩,
       ⟨qualifiesStandardAggravatedConsequence.reading.source, .relatedProvision,
        "第7条第1款通用加重升格档情形。"⟩]
     methods := [.literal, .systematic]
     conclusion := "通用事故后果已确证符合第7条第1款时定为加重档，否则已确证符合第6条第1款时定为基本档，均未确证时返回空值。"
     scopeNote := "第138条教育设施事故适用专门人身伤亡前置阶梯，不调用本通用定档函数。" },
   fun c =>
     if qualifiesStandardAggravatedConsequence.expected c == .established then
       some .aggravatedEspeciallyEgregious
     else if qualifiesStandardBasicConsequence.expected c == .established then
       some .basicSeriousConsequence
     else none⟩

/-- 八项生产安全实害罪名（第134条第1款、第134条第2款、第135条、第135条之一、第136条、第137条、第138条、第139条）在两级事故档位下的法定刑幅度路由。 -/
@[legal_model] def routeAccidentSentenceBand :
    LegalModel (ProductionSafetyOffence → AccidentSeverityTier → Option ProductionSentenceBand) :=
  ⟨{ source := ⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
        "2015-12-16", 7, "2"⟩,
        "实施刑法第一百三十四条第二款规定的行为，因而发生安全事故，具有本条第一款规定情形的，对相关责任人员，处五年以上有期徒刑。"⟩
     supporting := [
       ⟨accidentSeverityTiers.reading.source, .relatedProvision,
        "第134条第1款、第135条、第135条之一、第136条、第139条基本档均为三年以下有期徒刑或者拘役（无罚金）。"⟩,
       ⟨qualifiesStandardAggravatedConsequence.reading.source, .relatedProvision,
        "第134条第1款、第135条、第135条之一、第136条、第139条加重档均为三至七年有期徒刑（无罚金）。"⟩,
       ⟨evaluateStandardAccidentTier.reading.source, .relatedProvision,
        "第134条第2款基本档为五年以下有期徒刑或者拘役（无罚金），加重档为五年以上有期徒刑（无罚金）。"⟩,
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 7, "3"⟩,
          "实施刑法第一百三十七条规定的行为，因而发生安全事故，具有本条第一款规定情形的，对直接责任人员，处五年以上十年以下有期徒刑，并处罚金。"⟩,
        .relatedProvision, "第137条基本档为五年以下有期徒刑或拘役并处罚金，加重档为五至十年有期徒刑并处罚金。"⟩,
       ⟨qualifiesArt138BasicConsequence.reading.source, .relatedProvision,
        "第138条基本档为三年以下有期徒刑或者拘役，加重档（第7条第4款）为三至七年有期徒刑。"⟩]
     methods := [.literal, .systematic]
     conclusion := "八项实害罪名在基本档与加重档分别映射至精确主刑档位与罚金配置；第134条之一（危险犯）与第139条之一（事后报告犯）不适用本实害事故阶梯路由。"
     scopeNote := "第134条之一与第139条之一分别由专门构成与量刑路由函数处理。" },
   fun off tier =>
     match off with
     | .majorLiabilityAccident134Para1
     | .majorLaborSafety135
     | .largeMassEvent135_1
     | .dangerousArticles136
     | .educationalFacilities138
     | .fireSafetyLiability139 =>
       match tier with
       | .basicSeriousConsequence => some ⟨off, .upToThreeYearsOrDetention, .noFine⟩
       | .aggravatedEspeciallyEgregious => some ⟨off, .threeToSevenYearsFixedTerm, .noFine⟩
     | .forcedOrRecklessOrg134Para2 =>
       match tier with
       | .basicSeriousConsequence => some ⟨.forcedOrRecklessOrg134Para2, .upToFiveYearsOrDetention, .noFine⟩
       | .aggravatedEspeciallyEgregious => some ⟨.forcedOrRecklessOrg134Para2, .fiveYearsOrMoreFixedTerm, .noFine⟩
     | .engineeringQuality137 =>
       match tier with
       | .basicSeriousConsequence => some ⟨.engineeringQuality137, .upToFiveYearsOrDetention, .mandatoryConcurrentFine⟩
       | .aggravatedEspeciallyEgregious => some ⟨.engineeringQuality137, .fiveToTenYearsFixedTerm, .mandatoryConcurrentFine⟩
     | .dangerousOperations134_1 | .nonReportingFalseReporting139_1 => none⟩

/-- 第135条至第139条六项专门生产安全实害罪名的前置违法与通知抗命事实记录。 -/
@[legal_model] structure SpecializedAccidentPredicateFacts where
  role : ProductionSubjectRole
  engineeringUnit : Option EngineeringUnitKind
  safetyFacilitiesViolateStateRules : FactStatus
  massEventViolatesSafetyRules : FactStatus
  hazardousArticlesRuleViolated : FactStatus
  lowersEngineeringQualityViolatingStateRules : FactStatus
  knowsSchoolFacilityDangerous : FactStatus
  failsMeasuresOrTimelyReportOnSchool : FactStatus
  violatesFireSafetyRegulations : FactStatus
  notifiedByFireSupervisionToRectify : FactStatus
  refusesFireRectificationMeasures : FactStatus
  consequences : AccidentConsequenceFacts

/-- 第135条、第135条之一、第136条、第137条、第138条、第139条各自的主体、前置违法门禁（含第137条四类参建单位、第138条人身伤亡门禁、第139条消防监督通知拒不执行前置）与事故后果联锁核验。 -/
@[legal_model] def qualifiesSpecializedAccidentConviction :
    LegalModel (ProductionSafetyOffence → SpecializedAccidentPredicateFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 139 "1"
        "违反消防管理法规，经消防监督机构通知采取改正措施而拒绝执行，造成严重后果的，对直接责任人员，处三年以下有期徒刑或者拘役；后果特别严重的，处三年以上七年以下有期徒刑。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 135 "1"
        "安全生产设施或者安全生产条件不符合国家规定，因而发生重大伤亡事故或者造成其他严重后果的，对直接负责的主管人员和其他直接责任人员，处三年以下有期徒刑或者拘役；情节特别恶劣的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "第135条重大劳动安全事故罪前置要件。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 135 1) "1"
        "举办大型群众性活动违反安全管理规定，因而发生重大伤亡事故或者造成其他严重后果的，对直接负责的主管人员和其他直接责任人员，处三年以下有期徒刑或者拘役；情节特别恶劣的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "第135条之一大型群众性活动重大安全事故罪前置要件。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 136 "1"
        "违反爆炸性、易燃性、放射性、毒害性、腐蚀性物品的管理规定，在生产、储存、运输、使用中发生重大事故，造成严重后果的，处三年以下有期徒刑或者拘役；后果特别严重的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "第136条危险物品肇事罪前置要件。"⟩,
       ⟨engineeringUnitKinds.reading.source, .relatedProvision,
        "第137条工程重大安全事故罪四类参建单位与降低工程质量标准要件。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 138 "1"
        "明知校舍或者教育教学设施有危险，而不采取措施或者不及时报告，致使发生重大伤亡事故的，对直接责任人员，处三年以下有期徒刑或者拘役；后果特别严重的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "第138条教育设施重大安全事故罪明知危险不采取措施或不及时报告致重大伤亡要件。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第135至139条在主体适格基础上分别核验各自特定违法前提：第137条须隶属四类参建单位之一，第138条须达人身伤亡门槛，第139条须经消防监督机构通知采取改正措施而拒绝执行。"
     scopeNote := "第134条（第1、2款）、第134条之一、第139条之一不属于本六项专门领域实害犯函数范围，传入时返回否定以严格区分专属函数。"
     externalFacts := ["专门领域安全违规事实、工程参建单位属性、校舍危险明知状态、消防监督机构通知改正及拒不执行事实。"] },
   fun off f =>
     let roleOk := FactStatus.ofBool (subjectEligibleForOffence.expected off f.role)
     match off with
     | .majorLaborSafety135 =>
       roleOk.and (f.safetyFacilitiesViolateStateRules.and
         (qualifiesStandardBasicConsequence.expected f.consequences))
     | .largeMassEvent135_1 =>
       roleOk.and (f.massEventViolatesSafetyRules.and
         (qualifiesStandardBasicConsequence.expected f.consequences))
     | .dangerousArticles136 =>
       roleOk.and (f.hazardousArticlesRuleViolated.and
         (qualifiesStandardBasicConsequence.expected f.consequences))
     | .engineeringQuality137 =>
       roleOk.and ((FactStatus.ofBool f.engineeringUnit.isSome).and
         (f.lowersEngineeringQualityViolatingStateRules.and
           (qualifiesStandardBasicConsequence.expected f.consequences)))
     | .educationalFacilities138 =>
       roleOk.and (f.knowsSchoolFacilityDangerous.and
         (f.failsMeasuresOrTimelyReportOnSchool.and
           (qualifiesArt138BasicConsequence.expected f.consequences)))
     | .fireSafetyLiability139 =>
       roleOk.and (f.violatesFireSafetyRegulations.and
         (f.notifiedByFireSupervisionToRectify.and
           (f.refusesFireRectificationMeasures.and
             (qualifiesStandardBasicConsequence.expected f.consequences))))
     | .majorLiabilityAccident134Para1
     | .forcedOrRecklessOrg134Para2
     | .dangerousOperations134_1
     | .nonReportingFalseReporting139_1 => .negated⟩

theorem fashi2015Art6_basicThreshold_standard_iff_and_fen_boundaries :
    (∀ c : AccidentConsequenceFacts,
      qualifiesStandardBasicConsequence.expected c = .established ↔
        1 ≤ c.deaths ∨ 3 ≤ c.seriousInjuries ∨ 100_000_000 ≤ c.directLossFen ∨
        c.otherSeriousConsequence = .established) ∧
    qualifiesStandardBasicConsequence.expected
      ⟨0, 2, 99_999_999, .established, .negated, .negated, .negated⟩ = .negated ∧
    qualifiesStandardBasicConsequence.expected
      ⟨1, 0, 0, .negated, .negated, .negated, .negated⟩ = .established ∧
    qualifiesStandardBasicConsequence.expected
      ⟨0, 3, 0, .negated, .negated, .negated, .negated⟩ = .established ∧
    qualifiesStandardBasicConsequence.expected
      ⟨0, 0, 100_000_000, .negated, .negated, .negated, .negated⟩ = .established := by
  refine ⟨?_, by decide, by decide, by decide, by decide⟩
  intro c
  dsimp only [qualifiesStandardBasicConsequence]
  rw [or_established_iff, ofBool_established_iff]
  simp only [or_assoc]

theorem fashi2015Art7_aggravatedThreshold_standard_iff_and_primaryResponsibility_gate :
    (∀ c : AccidentConsequenceFacts,
      qualifiesStandardAggravatedConsequence.expected c = .established ↔
        ((3 ≤ c.deaths ∨ 10 ≤ c.seriousInjuries ∨ 500_000_000 ≤ c.directLossFen) ∧
         c.bearsPrimaryResponsibility = .established) ∨
        c.otherEspeciallyEgregious = .established) ∧
    qualifiesStandardAggravatedConsequence.expected
      ⟨2, 9, 499_999_999, .established, .negated, .negated, .negated⟩ = .negated ∧
    qualifiesStandardAggravatedConsequence.expected
      ⟨3, 0, 0, .established, .negated, .negated, .negated⟩ = .established ∧
    qualifiesStandardAggravatedConsequence.expected
      ⟨0, 10, 0, .established, .negated, .negated, .negated⟩ = .established ∧
    qualifiesStandardAggravatedConsequence.expected
      ⟨0, 0, 500_000_000, .established, .negated, .negated, .negated⟩ = .established ∧
    evaluateStandardAccidentTier.expected
      ⟨3, 10, 500_000_000, .negated, .negated, .negated, .negated⟩ =
      some .basicSeriousConsequence := by
  refine ⟨?_, by decide, by decide, by decide, by decide, by decide⟩
  intro c
  dsimp only [qualifiesStandardAggravatedConsequence]
  rw [or_established_iff, FactStatus.and_eq_established_iff, ofBool_established_iff]

theorem aggravated_implies_basic_and_ladder_monotonic
    (c₁ c₂ : AccidentConsequenceFacts)
    (hDeaths : c₁.deaths ≤ c₂.deaths)
    (hInj : c₁.seriousInjuries ≤ c₂.seriousInjuries)
    (hLoss : c₁.directLossFen ≤ c₂.directLossFen)
    (hResp : c₁.bearsPrimaryResponsibility = .established → c₂.bearsPrimaryResponsibility = .established)
    (hOtherB : c₁.otherSeriousConsequence = .established → c₂.otherSeriousConsequence = .established)
    (hOtherA : c₁.otherEspeciallyEgregious = .established → c₂.otherEspeciallyEgregious = .established) :
    (c₁.otherEspeciallyEgregious = .negated →
      qualifiesStandardAggravatedConsequence.expected c₁ = .established →
      qualifiesStandardBasicConsequence.expected c₁ = .established) ∧
    (qualifiesStandardBasicConsequence.expected c₁ = .established →
      qualifiesStandardBasicConsequence.expected c₂ = .established) ∧
    (qualifiesStandardAggravatedConsequence.expected c₁ = .established →
      qualifiesStandardAggravatedConsequence.expected c₂ = .established) := by
  have hBasicIff := fashi2015Art6_basicThreshold_standard_iff_and_fen_boundaries.1
  have hAggIff := fashi2015Art7_aggravatedThreshold_standard_iff_and_primaryResponsibility_gate.1
  refine ⟨?_, ?_, ?_⟩
  · intro hNoOther hAgg
    rw [hBasicIff]
    have hA := (hAggIff c₁).mp hAgg
    rcases hA with ⟨hQ, _⟩ | hE
    · rcases hQ with hd | hi | hl
      · left; omega
      · right; left; omega
      · right; right; left; omega
    · rw [hNoOther] at hE; cases hE
  · intro hB₁
    rw [hBasicIff] at hB₁ ⊢
    rcases hB₁ with hd | hi | hl | ho
    · left; omega
    · right; left; omega
    · right; right; left; omega
    · right; right; right; exact hOtherB ho
  · intro hA₁
    rw [hAggIff] at hA₁ ⊢
    rcases hA₁ with ⟨hQ, hR⟩ | ho
    · left
      refine ⟨?_, hResp hR⟩
      rcases hQ with hd | hi | hl
      · left; omega
      · right; left; omega
      · right; right; omega
    · right; exact hOtherA ho

theorem art134Para2_vs_art134Para1_strict_custodial_floor_and_ceiling_jump :
    routeAccidentSentenceBand.expected .majorLiabilityAccident134Para1 .basicSeriousConsequence =
      some ⟨.majorLiabilityAccident134Para1, .upToThreeYearsOrDetention, .noFine⟩ ∧
    routeAccidentSentenceBand.expected .forcedOrRecklessOrg134Para2 .basicSeriousConsequence =
      some ⟨.forcedOrRecklessOrg134Para2, .upToFiveYearsOrDetention, .noFine⟩ ∧
    (productionCustodialMonthBounds.expected .upToThreeYearsOrDetention).2 + 24 =
      (productionCustodialMonthBounds.expected .upToFiveYearsOrDetention).2 ∧
    routeAccidentSentenceBand.expected .majorLiabilityAccident134Para1 .aggravatedEspeciallyEgregious =
      some ⟨.majorLiabilityAccident134Para1, .threeToSevenYearsFixedTerm, .noFine⟩ ∧
    routeAccidentSentenceBand.expected .forcedOrRecklessOrg134Para2 .aggravatedEspeciallyEgregious =
      some ⟨.forcedOrRecklessOrg134Para2, .fiveYearsOrMoreFixedTerm, .noFine⟩ ∧
    routeAccidentSentenceBand.expected .engineeringQuality137 .aggravatedEspeciallyEgregious =
      some ⟨.engineeringQuality137, .fiveToTenYearsFixedTerm, .mandatoryConcurrentFine⟩ ∧
    (productionCustodialMonthBounds.expected .threeToSevenYearsFixedTerm).1 + 24 =
      (productionCustodialMonthBounds.expected .fiveYearsOrMoreFixedTerm).1 ∧
    (productionCustodialMonthBounds.expected .threeToSevenYearsFixedTerm).2 + 96 =
      (productionCustodialMonthBounds.expected .fiveYearsOrMoreFixedTerm).2 ∧
    (productionCustodialMonthBounds.expected .fiveToTenYearsFixedTerm).1 =
      (productionCustodialMonthBounds.expected .fiveYearsOrMoreFixedTerm).1 ∧
    (productionCustodialMonthBounds.expected .fiveToTenYearsFixedTerm).2 + 60 =
      (productionCustodialMonthBounds.expected .fiveYearsOrMoreFixedTerm).2 ∧
    routeAccidentSentenceBand.expected .engineeringQuality137 .basicSeriousConsequence =
      some ⟨.engineeringQuality137, .upToFiveYearsOrDetention, .mandatoryConcurrentFine⟩ ∧
    routeAccidentSentenceBand.expected .majorLaborSafety135 .basicSeriousConsequence =
      some ⟨.majorLaborSafety135, .upToThreeYearsOrDetention, .noFine⟩ ∧
    routeAccidentSentenceBand.expected .majorLaborSafety135 .aggravatedEspeciallyEgregious =
      some ⟨.majorLaborSafety135, .threeToSevenYearsFixedTerm, .noFine⟩ ∧
    routeAccidentSentenceBand.expected .largeMassEvent135_1 .aggravatedEspeciallyEgregious =
      some ⟨.largeMassEvent135_1, .threeToSevenYearsFixedTerm, .noFine⟩ ∧
    routeAccidentSentenceBand.expected .dangerousArticles136 .aggravatedEspeciallyEgregious =
      some ⟨.dangerousArticles136, .threeToSevenYearsFixedTerm, .noFine⟩ ∧
    routeAccidentSentenceBand.expected .educationalFacilities138 .aggravatedEspeciallyEgregious =
      some ⟨.educationalFacilities138, .threeToSevenYearsFixedTerm, .noFine⟩ ∧
    routeAccidentSentenceBand.expected .fireSafetyLiability139 .aggravatedEspeciallyEgregious =
      some ⟨.fireSafetyLiability139, .threeToSevenYearsFixedTerm, .noFine⟩ ∧
    routeAccidentSentenceBand.expected .dangerousOperations134_1 .basicSeriousConsequence = none ∧
    routeAccidentSentenceBand.expected .nonReportingFalseReporting139_1 .basicSeriousConsequence = none := by
  decide

theorem art138_casualtyGate_excludes_pureEconomicLoss_and_art7Para4_iff :
    (∀ c : AccidentConsequenceFacts,
      qualifiesArt138BasicConsequence.expected c = .established ↔
        1 ≤ c.deaths ∨ 3 ≤ c.seriousInjuries) ∧
    (∀ c : AccidentConsequenceFacts,
      qualifiesArt138AggravatedConsequence.expected c = .established ↔
        ((3 ≤ c.deaths ∨ 10 ≤ c.seriousInjuries) ∧ c.bearsPrimaryResponsibility = .established) ∨
        ((1 ≤ c.deaths ∨ 3 ≤ c.seriousInjuries) ∧
         ((500_000_000 ≤ c.directLossFen ∧ c.bearsPrimaryResponsibility = .established) ∨
          c.adverseSocialImpact = .established))) ∧
    (∀ lossFen : Nat,
      qualifiesArt138BasicConsequence.expected
        ⟨0, 2, lossFen, .established, .established, .established, .established⟩ = .negated ∧
      qualifiesArt138AggravatedConsequence.expected
        ⟨0, 2, lossFen, .established, .established, .established, .established⟩ = .negated) ∧
    qualifiesArt138AggravatedConsequence.expected
      ⟨1, 0, 499_999_999, .established, .negated, .negated, .negated⟩ = .negated ∧
    qualifiesArt138AggravatedConsequence.expected
      ⟨1, 0, 500_000_000, .established, .negated, .negated, .negated⟩ = .established ∧
    qualifiesArt138AggravatedConsequence.expected
      ⟨0, 3, 0, .negated, .negated, .negated, .established⟩ = .established ∧
    qualifiesArt138AggravatedConsequence.expected
      ⟨2, 9, 0, .established, .negated, .negated, .negated⟩ = .negated ∧
    qualifiesArt138AggravatedConsequence.expected
      ⟨3, 0, 0, .established, .negated, .negated, .negated⟩ = .established ∧
    qualifiesArt138AggravatedConsequence.expected
      ⟨0, 10, 0, .established, .negated, .negated, .negated⟩ = .established := by
  refine ⟨?_, ?_, ?_, by decide, by decide, by decide, by decide, by decide, by decide⟩
  · intro c
    dsimp only [qualifiesArt138BasicConsequence]
    exact ofBool_established_iff _
  · intro c
    dsimp only [qualifiesArt138AggravatedConsequence]
    simp only [or_established_iff, FactStatus.and_eq_established_iff, ofBool_established_iff]
  · intro _
    exact ⟨rfl, rfl⟩

theorem art135_to_139_predicates_and_art139_fireNotice_gate_iff
    (f : SpecializedAccidentPredicateFacts) :
    (qualifiesSpecializedAccidentConviction.expected .fireSafetyLiability139 f = .established ↔
      subjectEligibleForOffence.expected .fireSafetyLiability139 f.role = true ∧
      f.violatesFireSafetyRegulations = .established ∧
      f.notifiedByFireSupervisionToRectify = .established ∧
      f.refusesFireRectificationMeasures = .established ∧
      qualifiesStandardBasicConsequence.expected f.consequences = .established) ∧
    (f.notifiedByFireSupervisionToRectify = .negated →
      qualifiesSpecializedAccidentConviction.expected .fireSafetyLiability139 f = .negated) ∧
    (qualifiesSpecializedAccidentConviction.expected .engineeringQuality137 f = .established ↔
      subjectEligibleForOffence.expected .engineeringQuality137 f.role = true ∧
      f.engineeringUnit.isSome = true ∧
      f.lowersEngineeringQualityViolatingStateRules = .established ∧
      qualifiesStandardBasicConsequence.expected f.consequences = .established) ∧
    (qualifiesSpecializedAccidentConviction.expected .educationalFacilities138 f = .established ↔
      subjectEligibleForOffence.expected .educationalFacilities138 f.role = true ∧
      f.knowsSchoolFacilityDangerous = .established ∧
      f.failsMeasuresOrTimelyReportOnSchool = .established ∧
      (1 ≤ f.consequences.deaths ∨ 3 ≤ f.consequences.seriousInjuries)) ∧
    (qualifiesSpecializedAccidentConviction.expected .majorLaborSafety135 f = .established ↔
      subjectEligibleForOffence.expected .majorLaborSafety135 f.role = true ∧
      f.safetyFacilitiesViolateStateRules = .established ∧
      qualifiesStandardBasicConsequence.expected f.consequences = .established) ∧
    (qualifiesSpecializedAccidentConviction.expected .largeMassEvent135_1 f = .established ↔
      subjectEligibleForOffence.expected .largeMassEvent135_1 f.role = true ∧
      f.massEventViolatesSafetyRules = .established ∧
      qualifiesStandardBasicConsequence.expected f.consequences = .established) ∧
    (qualifiesSpecializedAccidentConviction.expected .dangerousArticles136 f = .established ↔
      subjectEligibleForOffence.expected .dangerousArticles136 f.role = true ∧
      f.hazardousArticlesRuleViolated = .established ∧
      qualifiesStandardBasicConsequence.expected f.consequences = .established) ∧
    qualifiesSpecializedAccidentConviction.expected .majorLiabilityAccident134Para1 f = .negated := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, rfl⟩
  · dsimp only [qualifiesSpecializedAccidentConviction]
    simp only [FactStatus.and_eq_established_iff]
    cases subjectEligibleForOffence.expected .fireSafetyLiability139 f.role <;>
      simp [FactStatus.ofBool]
  · intro hNoNotice
    dsimp only [qualifiesSpecializedAccidentConviction]
    simp only [and_negated_iff]
    right; right; left; exact hNoNotice
  · dsimp only [qualifiesSpecializedAccidentConviction]
    simp only [FactStatus.and_eq_established_iff]
    cases subjectEligibleForOffence.expected .engineeringQuality137 f.role <;>
      cases f.engineeringUnit.isSome <;>
      simp [FactStatus.ofBool]
  · dsimp only [qualifiesSpecializedAccidentConviction, qualifiesArt138BasicConsequence]
    simp only [FactStatus.and_eq_established_iff, ofBool_established_iff]
    cases subjectEligibleForOffence.expected .educationalFacilities138 f.role <;>
      simp [FactStatus.ofBool]
  · dsimp only [qualifiesSpecializedAccidentConviction]
    simp only [FactStatus.and_eq_established_iff]
    cases subjectEligibleForOffence.expected .majorLaborSafety135 f.role <;>
      simp [FactStatus.ofBool]
  · dsimp only [qualifiesSpecializedAccidentConviction]
    simp only [FactStatus.and_eq_established_iff]
    cases subjectEligibleForOffence.expected .largeMassEvent135_1 f.role <;>
      simp [FactStatus.ofBool]
  · dsimp only [qualifiesSpecializedAccidentConviction]
    simp only [FactStatus.and_eq_established_iff]
    cases subjectEligibleForOffence.expected .dangerousArticles136 f.role <;>
      simp [FactStatus.ofBool]

/-! ## 四、事故后不报谎报（第139条之一 × 《法释〔2015〕22号》第8、9条）、瞒报逃匿升格并罚、故意阻挠隐藏遗弃转致杀人伤害（第10条）及从重从轻并罚（第11至15条） -/

/-- 第139条之一与《法释〔2015〕22号》第8条界定的不报、谎报安全事故罪两级情节档位。 -/
@[legal_model, legal_non_action] inductive Art139_1SeverityTier where
  | seriousPlot
  | especiallySeriousPlot
  deriving DecidableEq, Repr

@[legal_model] def art139_1SeverityTiers :
    LegalModel (List Art139_1SeverityTier) :=
  ⟨{ source := ⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
        "2015-12-16", 8, "1"⟩,
        "在安全事故发生后，负有报告职责的人员不报或者谎报事故情况，贻误事故抢救，具有下列情形之一的，应当认定为刑法第一百三十九条之一规定的“情节严重”：\n（一）导致事故后果扩大，增加死亡一人以上，或者增加重伤三人以上，或者增加直接经济损失一百万元以上的；\n（二）实施下列行为之一，致使不能及时有效开展事故抢救的：\n1.决定不报、迟报、谎报事故情况或者指使、串通有关人员不报、迟报、谎报事故情况的；\n2．在事故抢救期间擅离职守或者逃匿的；\n3．伪造、破坏事故现场，或者转移、藏匿、毁灭遇难人员尸体，或者转移、藏匿受伤人员的；\n4．毁灭、伪造、隐匿与事故有关的图纸、记录、计算机数据等资料以及其他证据的；\n（三）其他情节严重的情形。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 8, "2"⟩,
          "具有下列情形之一的，应当认定为刑法第一百三十九条之一规定的“情节特别严重”：\n（一）导致事故后果扩大，增加死亡三人以上，或者增加重伤十人以上，或者增加直接经济损失五百万元以上的；\n（二）采用暴力、胁迫、命令等方式阻止他人报告事故情况，导致事故后果扩大的；\n（三）其他情节特别严重的情形。"⟩,
        .relatedProvision, "第8条第2款界定“情节特别严重”加重档（三至七年有期徒刑）。"⟩]
     methods := [.literal, .systematic]
     conclusion := "不报、谎报安全事故罪分设“情节严重”（三年以下有期徒刑或者拘役）与“情节特别严重”（三年以上七年以下有期徒刑）两级档位。"
     scopeNote := "事故结果扩大按不报、谎报贻误抢救所“增加”的死亡、重伤人数与直接经济损失分值计算。" },
   [.seriousPlot, .especiallySeriousPlot]⟩

@[legal_model] def art139_1SeverityTierTerms :
    LegalModel.EnumerationMapping art139_1SeverityTiers :=
  { entries := [
      ("情节严重", [.seriousPlot]),
      ("情节特别严重", [.especiallySeriousPlot])] }

/-- 第139条之一与《法释〔2015〕22号》第8、9条事故后不报、谎报及贻误抢救事实记录。 -/
@[legal_model] structure Art139_1ReportingFacts where
  role : ProductionSubjectRole
  colludesWithReportingDutyPerson : FactStatus
  failsOrFalselyReportsAfterAccident : FactStatus
  delaysAccidentRescue : FactStatus
  addedDeaths : Nat
  addedSeriousInjuries : Nat
  addedDirectLossFen : Nat
  decidesOrInstigatesNonOrFalseReport : FactStatus
  abandonsPostOrFleesDuringRescue : FactStatus
  destroysSceneOrHidesCorpsesOrInjured : FactStatus
  destroysDrawingsRecordsOrComputerData : FactStatus
  impedesTimelyEffectiveRescue : FactStatus
  otherSeriousReportingPlot : FactStatus
  blocksOthersReportingByViolenceThreatOrOrder : FactStatus
  blockingCausesConsequenceExpansion : FactStatus
  otherEspeciallySeriousReportingPlot : FactStatus

/-- 《法释〔2015〕22号》第4条与第9条：第139条之一正犯主体（负有报告职责人员）或非报告职责人员串通共犯适格判定。 -/
@[legal_model] def qualifiesArt139_1SubjectOrColluder :
    LegalModel (Art139_1ReportingFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
        "2015-12-16", 9, "1"⟩,
        "在安全事故发生后，与负有报告职责的人员串通，不报或者谎报事故情况，贻误事故抢救，情节严重的，依照刑法第一百三十九条之一的规定，以共犯论处。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 4, "1"⟩,
          "刑法第一百三十九条之一规定的“负有报告职责的人员”，是指负有组织、指挥或者管理职责的负责人、管理人员、实际控制人、投资人，以及其他负有报告职责的人员。"⟩,
        .relatedProvision, "第4条界定负有报告职责的正犯主体范围。"⟩]
     methods := [.literal, .systematic]
     conclusion := "行为人本身属于负有报告职责人员，或者虽无报告职责但在安全事故发生后与负有报告职责人员串通的，满足第139条之一主体（含共犯）条件。"
     scopeNote := "既无报告职责又未与负有报告职责人员串通的人员不构成第139条之一之罪。"
     externalFacts := ["行为人是否具有法定报告职责，或是否与负有报告职责人员串通。"] },
   fun f =>
     (FactStatus.ofBool (subjectEligibleForOffence.expected .nonReportingFalseReporting139_1 f.role)).or
       f.colludesWithReportingDutyPerson⟩

/-- 《法释〔2015〕22号》第8条第1款：第139条之一基本档“情节严重”三值要件核验。 -/
@[legal_model] def qualifiesArt139_1Serious :
    LegalModel (Art139_1ReportingFacts → FactStatus) :=
  ⟨{ source := art139_1SeverityTiers.reading.source
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 139 1) "1"
        "在安全事故发生后，负有报告职责的人员不报或者谎报事故情况，贻误事故抢救，情节严重的，处三年以下有期徒刑或者拘役；情节特别严重的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "刑法第139条之一规定安全事故发生后不报或谎报事故情况、贻误事故抢救且情节严重的入罪要件。"⟩,
       ⟨qualifiesArt139_1SubjectOrColluder.reading.source, .relatedProvision,
        "《法释〔2015〕22号》第9条串通共犯规则。"⟩]
     methods := [.literal, .systematic]
     conclusion := "适格主体（或串通共犯）在安全事故后不报或谎报并贻误抢救，且满足：（1）增加1死、3重伤或100万元以上直接经济损失；（2）实施决定/指使/串通瞒报、抢救期间擅离职守/逃匿、伪造破坏现场或藏匿转移遇难者尸体/伤员、毁灭伪造图纸记录计算机数据之一致使不能及时有效开展抢救；或（3）其他情节严重的，成立基本档。"
     scopeNote := "同时达到第8条第2款“情节特别严重”标准的，在量刑路由中优先升入三至七年加重档。"
     externalFacts := ["不报谎报与贻误抢救事实、增加伤亡及损失分值、逃匿毁证及阻碍有效抢救事实。"] },
   fun f =>
     let base := (qualifiesArt139_1SubjectOrColluder.expected f).and
       (f.failsOrFalselyReportsAfterAccident.and f.delaysAccidentRescue)
     let addedHarm := FactStatus.ofBool
       (decide (1 ≤ f.addedDeaths ∨ 3 ≤ f.addedSeriousInjuries ∨ 100_000_000 ≤ f.addedDirectLossFen))
     let fourActs := (f.decidesOrInstigatesNonOrFalseReport.or
       (f.abandonsPostOrFleesDuringRescue.or
         (f.destroysSceneOrHidesCorpsesOrInjured.or f.destroysDrawingsRecordsOrComputerData))).and
       f.impedesTimelyEffectiveRescue
     base.and (addedHarm.or (fourActs.or f.otherSeriousReportingPlot))⟩

/-- 《法释〔2015〕22号》第8条第2款：第139条之一加重档“情节特别严重”（三至七年有期徒刑）三值要件核验。 -/
@[legal_model] def qualifiesArt139_1EspeciallySerious :
    LegalModel (Art139_1ReportingFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
        "2015-12-16", 8, "2"⟩,
        "具有下列情形之一的，应当认定为刑法第一百三十九条之一规定的“情节特别严重”：\n（一）导致事故后果扩大，增加死亡三人以上，或者增加重伤十人以上，或者增加直接经济损失五百万元以上的；\n（二）采用暴力、胁迫、命令等方式阻止他人报告事故情况，导致事故后果扩大的；\n（三）其他情节特别严重的情形。"⟩
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 139 1) "1"
        "在安全事故发生后，负有报告职责的人员不报或者谎报事故情况，贻误事故抢救，情节严重的，处三年以下有期徒刑或者拘役；情节特别严重的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "第139条之一“情节特别严重的，处三年以上七年以下有期徒刑”。"⟩,
       ⟨art139_1SeverityTiers.reading.source, .relatedProvision,
        "须在安全事故后不报或谎报事故情况、贻误事故抢救的前提下认定情节特别严重。"⟩]
     methods := [.literal, .systematic]
     conclusion := "满足主体（或串通共犯）及不报谎报贻误抢救前提，且增加3死、10重伤或500万元（500,000,000分）以上直接经济损失，或者采用暴力、胁迫、命令等方式阻止他人报告导致事故后果扩大，或者具有其他情节特别严重情形的，成立“情节特别严重”。"
     scopeNote := "注意第8条第2款第1项不要求另行证明前序事故主要责任，凡因不报谎报贻误抢救导致增加3死/10重伤/500万元即直接升档。"
     externalFacts := ["因贻误抢救增加的死亡、重伤与损失分值，以及暴力胁迫命令阻止报告致后果扩大事实。"] },
   fun f =>
     let base := (qualifiesArt139_1SubjectOrColluder.expected f).and
       (f.failsOrFalselyReportsAfterAccident.and f.delaysAccidentRescue)
     let addedSevere := FactStatus.ofBool
       (decide (3 ≤ f.addedDeaths ∨ 10 ≤ f.addedSeriousInjuries ∨ 500_000_000 ≤ f.addedDirectLossFen))
     let coerciveBlock := f.blocksOthersReportingByViolenceThreatOrOrder.and
       f.blockingCausesConsequenceExpansion
     base.and (addedSevere.or (coerciveBlock.or f.otherEspeciallySeriousReportingPlot))⟩

/-- 第139条之一不报、谎报安全事故罪情节定档与法定刑幅度路由。 -/
@[legal_model] def routeArt139_1SentenceBand :
    LegalModel (Art139_1ReportingFacts → Option (Art139_1SeverityTier × ProductionSentenceBand)) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 139 1) "1"
        "在安全事故发生后，负有报告职责的人员不报或者谎报事故情况，贻误事故抢救，情节严重的，处三年以下有期徒刑或者拘役；情节特别严重的，处三年以上七年以下有期徒刑。"
     supporting := [
       ⟨art139_1SeverityTiers.reading.source, .relatedProvision,
        "《法释〔2015〕22号》第8条第1款情节严重对应0..36个月。"⟩,
       ⟨qualifiesArt139_1EspeciallySerious.reading.source, .relatedProvision,
        "《法释〔2015〕22号》第8条第2款情节特别严重对应36..84个月。"⟩]
     methods := [.literal, .systematic]
     conclusion := "情节特别严重确证成立时匹配三至七年有期徒刑（无罚金），否则情节严重确证成立时匹配三年以下有期徒刑或拘役（无罚金）。"
     scopeNote := "同一责任人既犯前序生产安全事故罪又犯本罪的，与前序生产安全犯罪依法数罪并罚。" },
   fun f =>
     if qualifiesArt139_1EspeciallySerious.expected f == .established then
       some (.especiallySeriousPlot, ⟨.nonReportingFalseReporting139_1, .threeToSevenYearsFixedTerm, .noFine⟩)
     else if qualifiesArt139_1Serious.expected f == .established then
       some (.seriousPlot, ⟨.nonReportingFalseReporting139_1, .upToThreeYearsOrDetention, .noFine⟩)
     else none⟩

/-- 事故后瞒报逃匿阻碍抢救导致的事故总后果升档与第139条之一数罪并罚联合评估输出。 -/
@[legal_model] structure PostAccidentEscalationOutcome where
  combinedAccidentBand : Option ProductionSentenceBand
  reportingBand : Option (Art139_1SeverityTier × ProductionSentenceBand)
  escalatedFromBasicInitialToAggravated : Bool
  requiresCumulativePunishment : Bool
  deriving DecidableEq, Repr

/-- 事故前序责任与事故后瞒报逃匿贻误抢救的复合效应模型：
1. 若后继阻挠/贻误抢救扩大之伤亡损失可归责于前序事故责任人（累计总死亡 `initial + added ≥ 3` 等且负主要责任，或构成其他特别恶劣情节），则即便初发伤亡仅处基本档（如 `1 ≤ initialDeaths < 3`），前序事故罪亦升入加重档（三至七年或五年以上）；
2. 若同一责任人同时成立前序生产安全犯罪与第139条之一不报、谎报安全事故罪，则依法实行数罪并罚。 -/
@[legal_model] def evaluatePostAccidentEscalationAndConcurrence :
    LegalModel (ProductionSafetyOffence → AccidentConsequenceFacts → Art139_1ReportingFacts → PostAccidentEscalationOutcome) :=
  ⟨{ source := ⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
        "2015-12-16", 7, "3"⟩,
        "实施刑法第一百三十七条规定的行为，因而发生安全事故，具有本条第一款规定情形的，对直接责任人员，处五年以上十年以下有期徒刑，并处罚金。"⟩
     supporting := [
       ⟨qualifiesStandardAggravatedConsequence.reading.source, .relatedProvision,
        "《法释〔2015〕22号》第7条第1、2款：累计伤亡损失达3死/10重伤/500万元且负主要责任或情节特别恶劣的升入加重档。"⟩,
       ⟨art139_1SeverityTiers.reading.source, .relatedProvision,
        "《法释〔2015〕22号》第8条：安全事故发生后不报、谎报贻误抢救独立评价第139条之一。"⟩,
       ⟨routeArt139_1SentenceBand.reading.source, .relatedProvision,
        "前序安全事故犯罪行为人在事故发生后又实施不报、谎报安全事故犯罪的，两罪独立成罪并数罪并罚。"⟩]
     methods := [.systematic]
     conclusion := "综合核算初发伤亡损失与事后贻误抢救扩大的伤亡损失：既识别由初发基本档向加重档的量刑跃迁，又识别前序生产安全事故罪同第139条之一的数罪并罚。"
     scopeNote := "若事后系故意阻挠开展抢救致死伤或隐藏遗弃被害人致死/重度残疾，另依《法释〔2015〕22号》第10条按故意杀人罪或故意伤害罪评价。" },
   fun off initial post =>
     let initialTier? := evaluateStandardAccidentTier.expected initial
     let totalConseq : AccidentConsequenceFacts :=
       { initial with
         deaths := initial.deaths + post.addedDeaths
         seriousInjuries := initial.seriousInjuries + post.addedSeriousInjuries
         directLossFen := initial.directLossFen + post.addedDirectLossFen }
     let combinedTier? := evaluateStandardAccidentTier.expected totalConseq
     let combinedBand? :=
       match combinedTier? with
       | some t => routeAccidentSentenceBand.expected off t
       | none => none
     let repBand? := routeArt139_1SentenceBand.expected post
     let escalated :=
       decide (initialTier? = some .basicSeriousConsequence ∧
               combinedTier? = some .aggravatedEspeciallyEgregious)
     let cumulative := combinedBand?.isSome && repBand?.isSome
     ⟨combinedBand?, repBand?, escalated, cumulative⟩⟩

/-- 《法释〔2015〕22号》第10、11、15条规定的五类事故关联转致或专门分流罪名。 -/
@[legal_model, legal_non_action] inductive PostAccidentOrSupervisoryRedirectCharge where
  | intentionalHomicide232
  | intentionalInjury234
  | substandardSafetyProduct146
  | abuseOfPowerOrDereliction397
  | nonReferralOfCriminalCase402
  deriving DecidableEq, Repr

@[legal_model] def postAccidentOrSupervisoryRedirectCharges :
    LegalModel (List PostAccidentOrSupervisoryRedirectCharge) :=
  ⟨{ source := ⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
        "2015-12-16", 10, "1"⟩,
        "在安全事故发生后，直接负责的主管人员和其他直接责任人员故意阻挠开展抢救，导致人员死亡或者重伤，或者为了逃避法律追究，对被害人进行隐藏、遗弃，致使被害人因无法得到救助而死亡或者重度残疾的，分别依照刑法第二百三十二条、第二百三十四条的规定，以故意杀人罪或者故意伤害罪定罪处罚。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 11, "1"⟩,
          "生产不符合保障人身、财产安全的国家标准、行业标准的安全设备，或者明知安全设备不符合保障人身、财产安全的国家标准、行业标准而进行销售，致使发生安全事故，造成严重后果的，依照刑法第一百四十六条的规定，以生产、销售不符合安全标准的产品罪定罪处罚。"⟩,
        .relatedProvision, "第11条安全设备不符合国标行标致事故转归第146条生产、销售不符合安全标准的产品罪。"⟩,
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 15, "1"⟩,
          "国家机关工作人员在履行安全监督管理职责时滥用职权、玩忽职守，致使公共财产、国家和人民利益遭受重大损失的，或者徇私舞弊，对发现的刑事案件依法应当移交司法机关追究刑事责任而不移交，情节严重的，分别依照刑法第三百九十七条、第四百零二条的规定，以滥用职权罪、玩忽职守罪或者徇私舞弊不移交刑事案件罪定罪处罚。"⟩,
        .relatedProvision, "第15条安全监管职责人员渎职分别归入第397条滥用职权罪、玩忽职守罪或第402条徇私舞弊不移交刑事案件罪。"⟩]
     methods := [.literal, .systematic]
     conclusion := "《法释〔2015〕22号》第10、11、15条明确将故意阻挠抢救/隐藏遗弃被害人、生产销售不合格安全设备及安全监管渎职分别转致或分流至第232、234、146、397、402条。"
     scopeNote := "同时构成前序重大责任事故等罪与事后故意杀人、故意伤害等独立故意犯罪的，依犯罪竞合与数罪并罚原理处断。" },
   [.intentionalHomicide232,
    .intentionalInjury234,
    .substandardSafetyProduct146,
    .abuseOfPowerOrDereliction397,
    .nonReferralOfCriminalCase402]⟩

@[legal_model] def postAccidentOrSupervisoryRedirectChargeTerms :
    LegalModel.EnumerationMapping postAccidentOrSupervisoryRedirectCharges :=
  { entries := [
      ("故意杀人罪", [.intentionalHomicide232]),
      ("故意伤害罪", [.intentionalInjury234]),
      ("不符合安全标准的产品罪", [.substandardSafetyProduct146]),
      ("滥用职权罪", [.abuseOfPowerOrDereliction397]),
      ("徇私舞弊不移交刑事案件罪", [.nonReferralOfCriminalCase402])] }

/-- 《法释〔2015〕22号》第10条事后故意阻挠抢救或隐藏、遗弃被害人致死伤事实记录。 -/
@[legal_model] structure Fashi2015Art10ObstructionFacts where
  isDirectlyResponsibleSupervisorOrPerson : FactStatus
  intentionallyObstructsRescue : FactStatus
  obstructionCausesDeath : FactStatus
  obstructionCausesSeriousInjury : FactStatus
  hidesOrAbandonsVictimToEvadeLiability : FactStatus
  abandonmentCausesDeath : FactStatus
  abandonmentCausesSevereDisability : FactStatus

/-- 《法释〔2015〕22号》第10条转化定罪路由：故意阻挠抢救致死或隐藏遗弃致死定故意杀人罪（第232条）；故意阻挠抢救致重伤或隐藏遗弃致重度残疾定故意伤害罪（第234条）。 -/
@[legal_model] def routeFashi2015Art10Conversion :
    LegalModel (Fashi2015Art10ObstructionFacts → Option PostAccidentOrSupervisoryRedirectCharge) :=
  ⟨{ source := postAccidentOrSupervisoryRedirectCharges.reading.source
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 232 "1"
        "故意杀人的，处死刑、无期徒刑或者十年以上有期徒刑；情节较轻的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "致人死亡时依照刑法第232条故意杀人罪定罪处罚。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 234 "2"
        "犯前款罪，致人重伤的，处三年以上十年以下有期徒刑；致人死亡或者以特别残忍手段致人重伤造成严重残疾的，处十年以上有期徒刑、无期徒刑或者死刑。本法另有规定的，依照规定。",
        .relatedProvision, "致人重伤或重度残疾时依照刑法第234条故意伤害罪定罪处罚。"⟩]
     methods := [.literal, .systematic]
     conclusion := "直接负责的主管人员和其他直接责任人员在事故后故意阻挠抢救致死或隐藏遗弃被害人致死的转归第232条故意杀人罪；未致死但故意阻挠抢救致重伤或隐藏遗弃致重度残疾的转归第234条故意伤害罪。"
     scopeNote := "隐藏遗弃分支明文要求达到死亡或者“重度残疾”（区别于阻挠抢救分支的“重伤”）。"
     externalFacts := ["事故后故意阻挠抢救或隐藏遗弃被害人的行为及死亡、重伤、重度残疾因果结论。"] },
   fun f =>
     if f.isDirectlyResponsibleSupervisorOrPerson == .established then
       let homicide :=
         (f.intentionallyObstructsRescue.and f.obstructionCausesDeath).or
           (f.hidesOrAbandonsVictimToEvadeLiability.and f.abandonmentCausesDeath)
       let injury :=
         (f.intentionallyObstructsRescue.and f.obstructionCausesSeriousInjury).or
           (f.hidesOrAbandonsVictimToEvadeLiability.and f.abandonmentCausesSevereDisability)
       if homicide == .established then some .intentionalHomicide232
       else if injury == .established then some .intentionalInjury234
       else none
     else none⟩

/-- 《法释〔2015〕22号》第11条与第15条不合格安全设备产销及安全监管渎职分流事实记录。 -/
@[legal_model] structure Fashi2015Art11And15Facts where
  producesOrKnowinglySellsSubstandardSafetyEquip : FactStatus
  causesSafetyAccidentSeriousConsequence : FactStatus
  isStateOrganOrDelegatedSafetySupervisor : FactStatus
  abusesPowerOrNeglectsDutyMajorLoss : FactStatus
  forPersonalGainFailsToReferCriminalCaseSerious : FactStatus

/-- 《法释〔2015〕22号》第11条与第15条（第1、2款）专门罪名分流列表。 -/
@[legal_model] def evaluateFashi2015Art11And15Charges :
    LegalModel (Fashi2015Art11And15Facts → List PostAccidentOrSupervisoryRedirectCharge) :=
  ⟨{ source := ⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
        "2015-12-16", 15, "1"⟩,
        "国家机关工作人员在履行安全监督管理职责时滥用职权、玩忽职守，致使公共财产、国家和人民利益遭受重大损失的，或者徇私舞弊，对发现的刑事案件依法应当移交司法机关追究刑事责任而不移交，情节严重的，分别依照刑法第三百九十七条、第四百零二条的规定，以滥用职权罪、玩忽职守罪或者徇私舞弊不移交刑事案件罪定罪处罚。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 15, "2"⟩,
          "公司、企业、事业单位的工作人员在依法或者受委托行使安全监督管理职责时滥用职权或者玩忽职守，构成犯罪的，应当依照《全国人民代表大会常务委员会关于〈中华人民共和国刑法〉第九章渎职罪主体适用问题的解释》的规定，适用渎职罪的规定追究刑事责任。"⟩,
        .relatedProvision, "依法或受委托行使安全监管职责的企事业单位人员同样适用渎职罪规定。"⟩,
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 11, "1"⟩,
          "生产不符合保障人身、财产安全的国家标准、行业标准的安全设备，或者明知安全设备不符合保障人身、财产安全的国家标准、行业标准而进行销售，致使发生安全事故，造成严重后果的，依照刑法第一百四十六条的规定，以生产、销售不符合安全标准的产品罪定罪处罚。"⟩,
        .relatedProvision, "第11条不合格安全设备致事故定第146条生产、销售不符合安全标准的产品罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 397 "1"
        "国家机关工作人员滥用职权或者玩忽职守，致使公共财产、国家和人民利益遭受重大损失的，处三年以下有期徒刑或者拘役；情节特别严重的，处三年以上七年以下有期徒刑。本法另有规定的，依照规定。",
        .relatedProvision, "刑法第397条滥用职权罪、玩忽职守罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 402 "1"
        "行政执法人员徇私舞弊，对依法应当移交司法机关追究刑事责任的不移交，情节严重的，处三年以下有期徒刑或者拘役；造成严重后果的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "刑法第402条徇私舞弊不移交刑事案件罪。"⟩]
     methods := [.literal, .systematic]
     conclusion := "按各专门分流要件确证状态输出第146条生产销售不符合安全标准的产品罪、第397条滥用职权/玩忽职守罪及第402条徇私舞弊不移交刑事案件罪。"
     scopeNote := "监管人员同时收受贿赂的并罚问题由第九章渎职罪模块另核。" },
   fun f =>
     (if (f.producesOrKnowinglySellsSubstandardSafetyEquip.and
           f.causesSafetyAccidentSeriousConsequence) == .established then
        [.substandardSafetyProduct146] else []) ++
     (if (f.isStateOrganOrDelegatedSafetySupervisor.and
           f.abusesPowerOrNeglectsDutyMajorLoss) == .established then
        [.abuseOfPowerOrDereliction397] else []) ++
     (if (f.isStateOrganOrDelegatedSafetySupervisor.and
           f.forPersonalGainFailsToReferCriminalCaseSerious) == .established then
        [.nonReferralOfCriminalCase402] else [])⟩

/-- 《法释〔2015〕22号》第12至14条从重处罚、酌情从轻处罚及行贿/贪污受贿数罪并罚事实记录。 -/
@[legal_model] structure Fashi2015SentencingAdjustmentFacts where
  unlicensedOrExpiredRevokedSafetyPermit : FactStatus
  disablesNecessaryMonitoringOrAlarm : FactStatus
  ignoresReportedAccidentHazard : FactStatus
  priorSafetyPenaltyWithinOneYear : FactStatus
  evadesInspectionByFraudOrBribery : FactStatus
  transfersAssetsPostAccidentToEvadeLiability : FactStatus
  otherHeavierCircumstance : FactStatus
  inspectionBriberyConstitutesArt389 : FactStatus
  stateFunctionaryIllegalInvestmentInProduction : FactStatus
  stateFunctionaryGraftOrBriberyLinkedToAccident : FactStatus
  constitutesGraftOrBriberyCrime : FactStatus
  activelyOrganizesOrJoinsPostAccidentRescue : FactStatus
  activelyCooperatesInvestigationAndCompensates : FactStatus

/-- 《法释〔2015〕22号》第12至14条量刑调节与数罪并罚判定结果。 -/
@[legal_model] structure Fashi2015SentencingAdjustmentResult where
  mandatoryHeavierPunishment : FactStatus
  discretionaryLenientPunishment : FactStatus
  cumulativePunishmentWithArt389Bribery : FactStatus
  cumulativePunishmentWithGraftOrBribery : FactStatus
  deriving DecidableEq, Repr

/-- 《法释〔2015〕22号》第12条（第1、2款）、第13条、第14条量刑从重、酌情从轻及行贿/贪污受贿数罪并罚综合核验。 -/
@[legal_model] def evaluateFashi2015Arts12To14Sentencing :
    LegalModel (Fashi2015SentencingAdjustmentFacts → Fashi2015SentencingAdjustmentResult) :=
  ⟨{ source := ⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
        "2015-12-16", 12, "1"⟩,
        "实施刑法第一百三十二条、第一百三十四条至第一百三十九条之一规定的犯罪行为，具有下列情形之一的，从重处罚：\n（一）未依法取得安全许可证件或者安全许可证件过期、被暂扣、吊销、注销后从事生产经营活动的；\n（二）关闭、破坏必要的安全监控和报警设备的；\n（三）已经发现事故隐患，经有关部门或者个人提出后，仍不采取措施的；\n（四）一年内曾因危害生产安全违法犯罪活动受过行政处罚或者刑事处罚的；\n（五）采取弄虚作假、行贿等手段，故意逃避、阻挠负有安全监督管理职责的部门实施监督检查的；\n（六）安全事故发生后转移财产意图逃避承担责任的；\n（七）其他从重处罚的情形。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 12, "2"⟩,
          "实施前款第五项规定的行为，同时构成刑法第三百八十九条规定的犯罪的，依照数罪并罚的规定处罚。"⟩,
        .relatedProvision, "第12条第2款行贿逃避安监检查同时构成第389条行贿罪的，数罪并罚。"⟩,
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 13, "1"⟩,
          "实施刑法第一百三十二条、第一百三十四条至第一百三十九条之一规定的犯罪行为，在安全事故发生后积极组织、参与事故抢救，或者积极配合调查、主动赔偿损失的，可以酌情从轻处罚。"⟩,
        .relatedProvision, "第13条事故后积极抢救或积极配合调查并主动赔偿损失的，可以酌情从轻处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 14, "1"⟩,
          "国家工作人员违反规定投资入股生产经营，构成本解释规定的有关犯罪的，或者国家工作人员的贪污、受贿犯罪行为与安全事故发生存在关联性的，从重处罚；同时构成贪污、受贿犯罪和危害生产安全犯罪的，依照数罪并罚的规定处罚。"⟩,
        .relatedProvision, "第14条国家工作人员违规投资入股或贪污受贿与事故关联的从重处罚，同时构成贪污受贿犯罪的数罪并罚。"⟩,
       ⟨⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
          "2015-12-16", 17, "1"⟩,
          "本解释自2015年12月16日起施行。本解释施行后，《最高人民法院、最高人民检察院关于办理危害矿山生产安全刑事案件具体应用法律若干问题的解释》（法释〔2007〕5号）同时废止。最高人民法院、最高人民检察院此前发布的司法解释和规范性文件与本解释不一致的，以本解释为准。"⟩,
        .relatedProvision, "《法释〔2015〕22号》施行及统一适用效力条款。"⟩]
     methods := [.literal, .systematic]
     conclusion := "具备第12条七项情形之一或第14条国家工作人员违规投资入股/贪腐关联情形之一的应当从重处罚；具备第13条积极抢救或配合调查主动赔偿情形的可酌情从轻处罚；逃避检查行贿构成第389条行贿罪或国家工作人员同时构成贪污受贿罪的依法数罪并罚。"
     scopeNote := "从重与从轻均在对应法定刑幅度内调节，不单独突破法定刑上下限。"
     externalFacts := ["无证作业、毁坏监控、一年内受罚前科、逃避检查行贿、事后转移财产、国家工作人员违规入股及事后积极抢救赔偿事实。"] },
   fun f =>
     let art12Heavier :=
       f.unlicensedOrExpiredRevokedSafetyPermit.or
         (f.disablesNecessaryMonitoringOrAlarm.or
           (f.ignoresReportedAccidentHazard.or
             (f.priorSafetyPenaltyWithinOneYear.or
               (f.evadesInspectionByFraudOrBribery.or
                 (f.transfersAssetsPostAccidentToEvadeLiability.or f.otherHeavierCircumstance)))))
     let art14Heavier :=
       f.stateFunctionaryIllegalInvestmentInProduction.or
         f.stateFunctionaryGraftOrBriberyLinkedToAccident
     let lenient :=
       f.activelyOrganizesOrJoinsPostAccidentRescue.or
         f.activelyCooperatesInvestigationAndCompensates
     let cum389 :=
       f.evadesInspectionByFraudOrBribery.and f.inspectionBriberyConstitutesArt389
     let cumGraftBribery :=
       art14Heavier.and f.constitutesGraftOrBriberyCrime
     { mandatoryHeavierPunishment := art12Heavier.or art14Heavier
       discretionaryLenientPunishment := lenient
       cumulativePunishmentWithArt389Bribery := cum389
       cumulativePunishmentWithGraftOrBribery := cumGraftBribery }⟩

theorem art139_1_fashi2015Art8_serious_and_especiallySerious_iff :
    (∀ f : Art139_1ReportingFacts,
      qualifiesArt139_1Serious.expected f = .established ↔
        qualifiesArt139_1SubjectOrColluder.expected f = .established ∧
        f.failsOrFalselyReportsAfterAccident = .established ∧
        f.delaysAccidentRescue = .established ∧
        ((1 ≤ f.addedDeaths ∨ 3 ≤ f.addedSeriousInjuries ∨ 100_000_000 ≤ f.addedDirectLossFen) ∨
         ((f.decidesOrInstigatesNonOrFalseReport = .established ∨
           f.abandonsPostOrFleesDuringRescue = .established ∨
           f.destroysSceneOrHidesCorpsesOrInjured = .established ∨
           f.destroysDrawingsRecordsOrComputerData = .established) ∧
          f.impedesTimelyEffectiveRescue = .established) ∨
         f.otherSeriousReportingPlot = .established)) ∧
    (∀ f : Art139_1ReportingFacts,
      qualifiesArt139_1EspeciallySerious.expected f = .established ↔
        qualifiesArt139_1SubjectOrColluder.expected f = .established ∧
        f.failsOrFalselyReportsAfterAccident = .established ∧
        f.delaysAccidentRescue = .established ∧
        ((3 ≤ f.addedDeaths ∨ 10 ≤ f.addedSeriousInjuries ∨ 500_000_000 ≤ f.addedDirectLossFen) ∨
         (f.blocksOthersReportingByViolenceThreatOrOrder = .established ∧
          f.blockingCausesConsequenceExpansion = .established) ∨
         f.otherEspeciallySeriousReportingPlot = .established)) ∧
    routeArt139_1SentenceBand.expected
      ⟨.organizingManagingResponsiblePerson, .negated, .established, .established,
       0, 2, 99_999_999, .negated, .negated, .negated, .negated, .established, .negated,
       .negated, .negated, .negated⟩ = none ∧
    routeArt139_1SentenceBand.expected
      ⟨.organizingManagingResponsiblePerson, .negated, .established, .established,
       1, 0, 0, .negated, .negated, .negated, .negated, .negated, .negated,
       .negated, .negated, .negated⟩ =
      some (.seriousPlot, ⟨.nonReportingFalseReporting139_1, .upToThreeYearsOrDetention, .noFine⟩) ∧
    routeArt139_1SentenceBand.expected
      ⟨.organizingManagingResponsiblePerson, .negated, .established, .established,
       0, 3, 0, .negated, .negated, .negated, .negated, .negated, .negated,
       .negated, .negated, .negated⟩ =
      some (.seriousPlot, ⟨.nonReportingFalseReporting139_1, .upToThreeYearsOrDetention, .noFine⟩) ∧
    routeArt139_1SentenceBand.expected
      ⟨.organizingManagingResponsiblePerson, .negated, .established, .established,
       0, 0, 100_000_000, .negated, .negated, .negated, .negated, .negated, .negated,
       .negated, .negated, .negated⟩ =
      some (.seriousPlot, ⟨.nonReportingFalseReporting139_1, .upToThreeYearsOrDetention, .noFine⟩) ∧
    routeArt139_1SentenceBand.expected
      ⟨.organizingManagingResponsiblePerson, .negated, .established, .established,
       2, 9, 499_999_999, .negated, .established, .negated, .negated, .established, .negated,
       .negated, .negated, .negated⟩ =
      some (.seriousPlot, ⟨.nonReportingFalseReporting139_1, .upToThreeYearsOrDetention, .noFine⟩) ∧
    routeArt139_1SentenceBand.expected
      ⟨.organizingManagingResponsiblePerson, .negated, .established, .established,
       3, 0, 0, .negated, .negated, .negated, .negated, .negated, .negated,
       .negated, .negated, .negated⟩ =
      some (.especiallySeriousPlot, ⟨.nonReportingFalseReporting139_1, .threeToSevenYearsFixedTerm, .noFine⟩) ∧
    routeArt139_1SentenceBand.expected
      ⟨.organizingManagingResponsiblePerson, .negated, .established, .established,
       0, 10, 0, .negated, .negated, .negated, .negated, .negated, .negated,
       .negated, .negated, .negated⟩ =
      some (.especiallySeriousPlot, ⟨.nonReportingFalseReporting139_1, .threeToSevenYearsFixedTerm, .noFine⟩) ∧
    routeArt139_1SentenceBand.expected
      ⟨.organizingManagingResponsiblePerson, .negated, .established, .established,
       0, 0, 500_000_000, .negated, .negated, .negated, .negated, .negated, .negated,
       .negated, .negated, .negated⟩ =
      some (.especiallySeriousPlot, ⟨.nonReportingFalseReporting139_1, .threeToSevenYearsFixedTerm, .noFine⟩) := by
  refine ⟨?_, ?_, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩
  · intro f
    dsimp only [qualifiesArt139_1Serious]
    simp only [FactStatus.and_eq_established_iff, or_established_iff, ofBool_established_iff, and_assoc]
  · intro f
    dsimp only [qualifiesArt139_1EspeciallySerious]
    simp only [FactStatus.and_eq_established_iff, or_established_iff, ofBool_established_iff, and_assoc]

theorem art139_1_fashi2015Art9_nonDutyColluder_accomplice_iff (f : Art139_1ReportingFacts) :
    (qualifiesArt139_1SubjectOrColluder.expected f = .established ↔
      (isSupervisoryOrControllerRole.expected f.role = true ∨
       f.role = .otherReportingDutyPersonnel ∨
       f.colludesWithReportingDutyPerson = .established)) ∧
    (f.role = .directOperationWorker →
      f.colludesWithReportingDutyPerson = .negated →
      routeArt139_1SentenceBand.expected f = none) := by
  constructor
  · dsimp only [qualifiesArt139_1SubjectOrColluder, subjectEligibleForOffence, isSupervisoryOrControllerRole]
    cases f.role <;> cases f.colludesWithReportingDutyPerson <;> decide
  · intro hWorker hNoCollude
    have hSubjNeg : qualifiesArt139_1SubjectOrColluder.expected f = .negated := by
      dsimp only [qualifiesArt139_1SubjectOrColluder]
      rw [hWorker, hNoCollude]
      rfl
    have hEspNeg : qualifiesArt139_1EspeciallySerious.expected f = .negated := by
      dsimp only [qualifiesArt139_1EspeciallySerious]
      rw [hSubjNeg]
      rfl
    have hSerNeg : qualifiesArt139_1Serious.expected f = .negated := by
      dsimp only [qualifiesArt139_1Serious]
      rw [hSubjNeg]
      rfl
    dsimp only [routeArt139_1SentenceBand]
    rw [hEspNeg, hSerNeg]
    rfl

theorem postAccident_concealment_escalation_and_cumulativePunishment_iff :
    let initialOneDeath : AccidentConsequenceFacts :=
      ⟨1, 0, 0, .established, .negated, .negated, .negated⟩
    let fleeZeroAdded : Art139_1ReportingFacts :=
      ⟨.organizingManagingResponsiblePerson, .negated, .established, .established,
       0, 0, 0, .negated, .established, .negated, .negated, .established, .negated,
       .negated, .negated, .negated⟩
    let concealTwoAddedDeaths : Art139_1ReportingFacts :=
      ⟨.organizingManagingResponsiblePerson, .negated, .established, .established,
       2, 0, 0, .established, .negated, .established, .negated, .established, .negated,
       .negated, .negated, .negated⟩
    let violentThreeAddedDeaths : Art139_1ReportingFacts :=
      ⟨.actualController, .negated, .established, .established,
       3, 0, 0, .established, .negated, .negated, .negated, .established, .negated,
       .established, .established, .negated⟩
    evaluateStandardAccidentTier.expected initialOneDeath = some .basicSeriousConsequence ∧
    evaluatePostAccidentEscalationAndConcurrence.expected
      .majorLiabilityAccident134Para1 initialOneDeath fleeZeroAdded =
      { combinedAccidentBand := some ⟨.majorLiabilityAccident134Para1, .upToThreeYearsOrDetention, .noFine⟩
        reportingBand := some (.seriousPlot, ⟨.nonReportingFalseReporting139_1, .upToThreeYearsOrDetention, .noFine⟩)
        escalatedFromBasicInitialToAggravated := false
        requiresCumulativePunishment := true } ∧
    evaluatePostAccidentEscalationAndConcurrence.expected
      .majorLiabilityAccident134Para1 initialOneDeath concealTwoAddedDeaths =
      { combinedAccidentBand := some ⟨.majorLiabilityAccident134Para1, .threeToSevenYearsFixedTerm, .noFine⟩
        reportingBand := some (.seriousPlot, ⟨.nonReportingFalseReporting139_1, .upToThreeYearsOrDetention, .noFine⟩)
        escalatedFromBasicInitialToAggravated := true
        requiresCumulativePunishment := true } ∧
    evaluatePostAccidentEscalationAndConcurrence.expected
      .forcedOrRecklessOrg134Para2 initialOneDeath violentThreeAddedDeaths =
      { combinedAccidentBand := some ⟨.forcedOrRecklessOrg134Para2, .fiveYearsOrMoreFixedTerm, .noFine⟩
        reportingBand := some (.especiallySeriousPlot, ⟨.nonReportingFalseReporting139_1, .threeToSevenYearsFixedTerm, .noFine⟩)
        escalatedFromBasicInitialToAggravated := true
        requiresCumulativePunishment := true } ∧
    (∀ (off : ProductionSafetyOffence) (init : AccidentConsequenceFacts) (post : Art139_1ReportingFacts),
      (evaluatePostAccidentEscalationAndConcurrence.expected off init post).requiresCumulativePunishment = true ↔
        (evaluatePostAccidentEscalationAndConcurrence.expected off init post).combinedAccidentBand.isSome = true ∧
        (evaluatePostAccidentEscalationAndConcurrence.expected off init post).reportingBand.isSome = true) := by
  refine ⟨by decide, by decide, by decide, by decide, ?_⟩
  intro off init post
  dsimp only [evaluatePostAccidentEscalationAndConcurrence]
  simp [Bool.and_eq_true]

theorem fashi2015Art10_rescueObstruction_victimAbandonment_homicide_injury_conversion_iff
    (f : Fashi2015Art10ObstructionFacts) (s : Fashi2015Art11And15Facts) :
    (routeFashi2015Art10Conversion.expected f = some .intentionalHomicide232 ↔
      f.isDirectlyResponsibleSupervisorOrPerson = .established ∧
      ((f.intentionallyObstructsRescue = .established ∧ f.obstructionCausesDeath = .established) ∨
       (f.hidesOrAbandonsVictimToEvadeLiability = .established ∧ f.abandonmentCausesDeath = .established))) ∧
    (routeFashi2015Art10Conversion.expected f = some .intentionalInjury234 ↔
      f.isDirectlyResponsibleSupervisorOrPerson = .established ∧
      routeFashi2015Art10Conversion.expected f ≠ some .intentionalHomicide232 ∧
      ((f.intentionallyObstructsRescue = .established ∧ f.obstructionCausesSeriousInjury = .established) ∨
       (f.hidesOrAbandonsVictimToEvadeLiability = .established ∧ f.abandonmentCausesSevereDisability = .established))) ∧
    (.substandardSafetyProduct146 ∈ evaluateFashi2015Art11And15Charges.expected s ↔
      s.producesOrKnowinglySellsSubstandardSafetyEquip = .established ∧
      s.causesSafetyAccidentSeriousConsequence = .established) ∧
    (.abuseOfPowerOrDereliction397 ∈ evaluateFashi2015Art11And15Charges.expected s ↔
      s.isStateOrganOrDelegatedSafetySupervisor = .established ∧
      s.abusesPowerOrNeglectsDutyMajorLoss = .established) ∧
    (.nonReferralOfCriminalCase402 ∈ evaluateFashi2015Art11And15Charges.expected s ↔
      s.isStateOrganOrDelegatedSafetySupervisor = .established ∧
      s.forPersonalGainFailsToReferCriminalCaseSerious = .established) := by
  let hom := (f.intentionallyObstructsRescue.and f.obstructionCausesDeath).or
    (f.hidesOrAbandonsVictimToEvadeLiability.and f.abandonmentCausesDeath)
  let inj := (f.intentionallyObstructsRescue.and f.obstructionCausesSeriousInjury).or
    (f.hidesOrAbandonsVictimToEvadeLiability.and f.abandonmentCausesSevereDisability)
  have hHomIff : hom = .established ↔
      (f.intentionallyObstructsRescue = .established ∧ f.obstructionCausesDeath = .established) ∨
      (f.hidesOrAbandonsVictimToEvadeLiability = .established ∧ f.abandonmentCausesDeath = .established) := by
    dsimp only [hom]
    simp only [or_established_iff, FactStatus.and_eq_established_iff]
  have hInjIff : inj = .established ↔
      (f.intentionallyObstructsRescue = .established ∧ f.obstructionCausesSeriousInjury = .established) ∨
      (f.hidesOrAbandonsVictimToEvadeLiability = .established ∧ f.abandonmentCausesSevereDisability = .established) := by
    dsimp only [inj]
    simp only [or_established_iff, FactStatus.and_eq_established_iff]
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · dsimp only [routeFashi2015Art10Conversion]
    rw [← hHomIff]
    change (if f.isDirectlyResponsibleSupervisorOrPerson == .established then
              if hom == .established then some PostAccidentOrSupervisoryRedirectCharge.intentionalHomicide232
              else if inj == .established then some PostAccidentOrSupervisoryRedirectCharge.intentionalInjury234
              else none
            else none) = some PostAccidentOrSupervisoryRedirectCharge.intentionalHomicide232 ↔ _
    cases f.isDirectlyResponsibleSupervisorOrPerson <;> cases hom <;> cases inj <;> decide
  · dsimp only [routeFashi2015Art10Conversion]
    rw [← hInjIff]
    change (if f.isDirectlyResponsibleSupervisorOrPerson == .established then
              if hom == .established then some PostAccidentOrSupervisoryRedirectCharge.intentionalHomicide232
              else if inj == .established then some PostAccidentOrSupervisoryRedirectCharge.intentionalInjury234
              else none
            else none) = some PostAccidentOrSupervisoryRedirectCharge.intentionalInjury234 ↔
           f.isDirectlyResponsibleSupervisorOrPerson = .established ∧
           (if f.isDirectlyResponsibleSupervisorOrPerson == .established then
              if hom == .established then some PostAccidentOrSupervisoryRedirectCharge.intentionalHomicide232
              else if inj == .established then some PostAccidentOrSupervisoryRedirectCharge.intentionalInjury234
              else none
            else none) ≠ some PostAccidentOrSupervisoryRedirectCharge.intentionalHomicide232 ∧ _
    cases f.isDirectlyResponsibleSupervisorOrPerson <;> cases hom <;> cases inj <;> decide
  · let c1 := s.producesOrKnowinglySellsSubstandardSafetyEquip.and s.causesSafetyAccidentSeriousConsequence
    let c2 := s.isStateOrganOrDelegatedSafetySupervisor.and s.abusesPowerOrNeglectsDutyMajorLoss
    let c3 := s.isStateOrganOrDelegatedSafetySupervisor.and s.forPersonalGainFailsToReferCriminalCaseSerious
    have hc1 : c1 = .established ↔
        s.producesOrKnowinglySellsSubstandardSafetyEquip = .established ∧
        s.causesSafetyAccidentSeriousConsequence = .established :=
      FactStatus.and_eq_established_iff _ _
    change PostAccidentOrSupervisoryRedirectCharge.substandardSafetyProduct146 ∈
      ((if c1 == .established then [PostAccidentOrSupervisoryRedirectCharge.substandardSafetyProduct146] else []) ++
       (if c2 == .established then [PostAccidentOrSupervisoryRedirectCharge.abuseOfPowerOrDereliction397] else []) ++
       (if c3 == .established then [PostAccidentOrSupervisoryRedirectCharge.nonReferralOfCriminalCase402] else [])) ↔ _
    rw [← hc1]
    cases c1 <;> cases c2 <;> cases c3 <;> decide
  · let c1 := s.producesOrKnowinglySellsSubstandardSafetyEquip.and s.causesSafetyAccidentSeriousConsequence
    let c2 := s.isStateOrganOrDelegatedSafetySupervisor.and s.abusesPowerOrNeglectsDutyMajorLoss
    let c3 := s.isStateOrganOrDelegatedSafetySupervisor.and s.forPersonalGainFailsToReferCriminalCaseSerious
    have hc2 : c2 = .established ↔
        s.isStateOrganOrDelegatedSafetySupervisor = .established ∧
        s.abusesPowerOrNeglectsDutyMajorLoss = .established :=
      FactStatus.and_eq_established_iff _ _
    change PostAccidentOrSupervisoryRedirectCharge.abuseOfPowerOrDereliction397 ∈
      ((if c1 == .established then [PostAccidentOrSupervisoryRedirectCharge.substandardSafetyProduct146] else []) ++
       (if c2 == .established then [PostAccidentOrSupervisoryRedirectCharge.abuseOfPowerOrDereliction397] else []) ++
       (if c3 == .established then [PostAccidentOrSupervisoryRedirectCharge.nonReferralOfCriminalCase402] else [])) ↔ _
    rw [← hc2]
    cases c1 <;> cases c2 <;> cases c3 <;> decide
  · let c1 := s.producesOrKnowinglySellsSubstandardSafetyEquip.and s.causesSafetyAccidentSeriousConsequence
    let c2 := s.isStateOrganOrDelegatedSafetySupervisor.and s.abusesPowerOrNeglectsDutyMajorLoss
    let c3 := s.isStateOrganOrDelegatedSafetySupervisor.and s.forPersonalGainFailsToReferCriminalCaseSerious
    have hc3 : c3 = .established ↔
        s.isStateOrganOrDelegatedSafetySupervisor = .established ∧
        s.forPersonalGainFailsToReferCriminalCaseSerious = .established :=
      FactStatus.and_eq_established_iff _ _
    change PostAccidentOrSupervisoryRedirectCharge.nonReferralOfCriminalCase402 ∈
      ((if c1 == .established then [PostAccidentOrSupervisoryRedirectCharge.substandardSafetyProduct146] else []) ++
       (if c2 == .established then [PostAccidentOrSupervisoryRedirectCharge.abuseOfPowerOrDereliction397] else []) ++
       (if c3 == .established then [PostAccidentOrSupervisoryRedirectCharge.nonReferralOfCriminalCase402] else [])) ↔ _
    rw [← hc3]
    cases c1 <;> cases c2 <;> cases c3 <;> decide

theorem fashi2015Arts12To14_heavier_lenient_and_briberyGraft_cumulative_iff
    (f : Fashi2015SentencingAdjustmentFacts) :
    ((evaluateFashi2015Arts12To14Sentencing.expected f).mandatoryHeavierPunishment = .established ↔
      f.unlicensedOrExpiredRevokedSafetyPermit = .established ∨
      f.disablesNecessaryMonitoringOrAlarm = .established ∨
      f.ignoresReportedAccidentHazard = .established ∨
      f.priorSafetyPenaltyWithinOneYear = .established ∨
      f.evadesInspectionByFraudOrBribery = .established ∨
      f.transfersAssetsPostAccidentToEvadeLiability = .established ∨
      f.otherHeavierCircumstance = .established ∨
      f.stateFunctionaryIllegalInvestmentInProduction = .established ∨
      f.stateFunctionaryGraftOrBriberyLinkedToAccident = .established) ∧
    ((evaluateFashi2015Arts12To14Sentencing.expected f).discretionaryLenientPunishment = .established ↔
      f.activelyOrganizesOrJoinsPostAccidentRescue = .established ∨
      f.activelyCooperatesInvestigationAndCompensates = .established) ∧
    ((evaluateFashi2015Arts12To14Sentencing.expected f).cumulativePunishmentWithArt389Bribery = .established ↔
      f.evadesInspectionByFraudOrBribery = .established ∧
      f.inspectionBriberyConstitutesArt389 = .established) ∧
    ((evaluateFashi2015Arts12To14Sentencing.expected f).cumulativePunishmentWithGraftOrBribery = .established ↔
      (f.stateFunctionaryIllegalInvestmentInProduction = .established ∨
       f.stateFunctionaryGraftOrBriberyLinkedToAccident = .established) ∧
      f.constitutesGraftOrBriberyCrime = .established) := by
  dsimp only [evaluateFashi2015Arts12To14Sentencing]
  simp [or_established_iff, FactStatus.and_eq_established_iff, or_assoc]

/-! ## 五、《刑法修正案（十一）》第134条之一危险作业罪三项行为、行政责令前置门禁、实害转化与排险从宽（第134条之一 × 《法释〔2022〕19号》第2至5、10、11条） -/

/-- 第134条之一第1款第（一）至（三）项明文列举的三类高度危险违规作业行为。 -/
@[legal_model, legal_non_action] inductive DangerousOperationProng where
  | tamperingSafetyEquipmentOrData
  | refusingRegulatoryStopOrRectificationOrder
  | unlicensedHighRiskOperation
  deriving DecidableEq, Repr

@[legal_model] def dangerousOperationProngs :
    LegalModel (List DangerousOperationProng) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 134 1) "1"
        "在生产、作业中违反有关安全管理的规定，有下列情形之一，具有发生重大伤亡事故或者其他严重后果的现实危险的，处一年以下有期徒刑、拘役或者管制："
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 134 1) "1.1"
        "（一）关闭、破坏直接关系生产安全的监控、报警、防护、救生设备、设施，或者篡改、隐瞒、销毁其相关数据、信息的；",
        .relatedProvision, "第1项关闭破坏直接关系生产安全设备设施或篡改隐瞒销毁数据信息。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 134 1) "1.2"
        "（二）因存在重大事故隐患被依法责令停产停业、停止施工、停止使用有关设备、设施、场所或者立即采取排除危险的整改措施，而拒不执行的；",
        .relatedProvision, "第2项因存在重大事故隐患被依法责令停产停工停用或立即整改而拒不执行。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 134 1) "1.3"
        "（三）涉及安全生产的事项未经依法批准或者许可，擅自从事矿山开采、金属冶炼、建筑施工，以及危险物品生产、经营、储存等高度危险的生产作业活动的。",
        .relatedProvision, "第3项未经依法批准或者许可擅自从事高度危险生产作业活动。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第134条之一危险作业罪在违反安全管理规定与现实危险前提下，限定于关闭破坏安全设备数据、拒不执行重大隐患停产整改行政命令、无证擅自从事高度危险生产作业三项法定行为。"
     scopeNote := "本罪系现实具体危险犯，不以实际发生人员伤亡或者直接经济损失为构成要件。" },
   [.tamperingSafetyEquipmentOrData,
    .refusingRegulatoryStopOrRectificationOrder,
    .unlicensedHighRiskOperation]⟩

@[legal_model] def dangerousOperationProngTerms :
    LegalModel.EnumerationMapping dangerousOperationProngs :=
  { entries := [
      ("关闭、破坏直接关系生产安全", [.tamperingSafetyEquipmentOrData]),
      ("因存在重大事故隐患被依法责令", [.refusingRegulatoryStopOrRectificationOrder]),
      ("未经依法批准或者许可", [.unlicensedHighRiskOperation])] }

/-- 《法释〔2022〕19号》第3条第1款界定第134条之一第2项“拒不执行”的三类表现形式。 -/
@[legal_model, legal_non_action] inductive OrderRefusalManner where
  | unjustifiedIntentionalNonExecution
  | fabricatingHazardEliminationToEvade
  | briberyOrImproperMeansToEvade
  deriving DecidableEq, Repr

@[legal_model] def orderRefusalManners :
    LegalModel (List OrderRefusalManner) :=
  ⟨{ source := ⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
        "2022-12-19", 3, "1"⟩,
        "因存在重大事故隐患被依法责令停产停业、停止施工、停止使用有关设备、设施、场所或者立即采取排除危险的整改措施，有下列情形之一的，属于刑法第一百三十四条之一第二项规定的“拒不执行”：\n（一）无正当理由故意不执行各级人民政府或者负有安全生产监督管理职责的部门依法作出的上述行政决定、命令的；\n（二）虚构重大事故隐患已经排除的事实，规避、干扰执行各级人民政府或者负有安全生产监督管理职责的部门依法作出的上述行政决定、命令的；\n（三）以行贿等不正当手段，规避、干扰执行各级人民政府或者负有安全生产监督管理职责的部门依法作出的上述行政决定、命令的。"⟩
     methods := [.literal]
     conclusion := "第134条之一第2项“拒不执行”涵盖无正当理由故意不执行、虚构重大隐患已排除以规避干扰执行、以行贿等不正当手段规避干扰执行三类情形。"
     scopeNote := "第3项同时构成行贿罪或单位行贿罪的，依第3条第2款数罪并罚。" },
   [.unjustifiedIntentionalNonExecution,
    .fabricatingHazardEliminationToEvade,
    .briberyOrImproperMeansToEvade]⟩

@[legal_model] def orderRefusalMannerTerms :
    LegalModel.EnumerationMapping orderRefusalManners :=
  { entries := [
      ("无正当理由故意不执行", [.unjustifiedIntentionalNonExecution]),
      ("虚构重大事故隐患已经排除", [.fabricatingHazardEliminationToEvade]),
      ("以行贿等不正当手段", [.briberyOrImproperMeansToEvade])] }

/-- 第134条之一第3项明文列举的四类高度危险生产作业领域。 -/
@[legal_model, legal_non_action] inductive HighRiskOperationSector where
  | mineExtraction
  | metalSmelting
  | buildingConstruction
  | hazardousArticlesProductionOperationStorage
  deriving DecidableEq, Repr

@[legal_model] def highRiskOperationSectors :
    LegalModel (List HighRiskOperationSector) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 134 1) "1.3"
        "（三）涉及安全生产的事项未经依法批准或者许可，擅自从事矿山开采、金属冶炼、建筑施工，以及危险物品生产、经营、储存等高度危险的生产作业活动的。"
     methods := [.literal]
     conclusion := "第134条之一第3项典型列举矿山开采、金属冶炼、建筑施工及危险物品生产、经营、储存四类高度危险生产作业领域。"
     scopeNote := "条文含“等高度危险的生产作业活动”，危险物品范围依《法释〔2022〕19号》第4条第2款按《安全生产法》第117条确定。" },
   [.mineExtraction,
    .metalSmelting,
    .buildingConstruction,
    .hazardousArticlesProductionOperationStorage]⟩

@[legal_model] def highRiskOperationSectorTerms :
    LegalModel.EnumerationMapping highRiskOperationSectors :=
  { entries := [
      ("矿山开采", [.mineExtraction]),
      ("金属冶炼", [.metalSmelting]),
      ("建筑施工", [.buildingConstruction]),
      ("危险物品生产、经营、储存", [.hazardousArticlesProductionOperationStorage])] }

/-- 《法释〔2022〕19号》第10条规定的危险作业行为人积极配合排除事故隐患、认罪认罚三阶从宽与出罪处置。 -/
@[legal_model, legal_non_action] inductive HazardEliminationDisposition where
  | lenientPunishment
  | nonProsecutionOrPenaltyExemption
  | notTreatedAsCrime
  deriving DecidableEq, Repr

@[legal_model] def hazardEliminationDispositions :
    LegalModel (List HazardEliminationDisposition) :=
  ⟨{ source := ⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
        "2022-12-19", 10, "1"⟩,
        "有刑法第一百三十四条之一行为，积极配合公安机关或者负有安全生产监督管理职责的部门采取措施排除事故隐患，确有悔改表现，认罪认罚的，可以依法从宽处罚；犯罪情节轻微不需要判处刑罚的，可以不起诉或者免予刑事处罚；情节显著轻微危害不大的，不作为犯罪处理。"⟩
     methods := [.literal]
     conclusion := "《法释〔2022〕19号》第10条按情节轻重设置依法从宽处罚、不起诉或者免予刑事处罚、不作为犯罪处理三级梯度处置。"
     scopeNote := "被不起诉或免予刑事处罚但需给予行政处罚或政务处分的，依第11条移送有关主管机关处理。" },
   [.lenientPunishment,
    .nonProsecutionOrPenaltyExemption,
    .notTreatedAsCrime]⟩

@[legal_model] def hazardEliminationDispositionTerms :
    LegalModel.EnumerationMapping hazardEliminationDispositions :=
  { entries := [
      ("可以依法从宽处罚", [.lenientPunishment]),
      ("可以不起诉或者免予刑事处罚", [.nonProsecutionOrPenaltyExemption]),
      ("不作为犯罪处理", [.notTreatedAsCrime])] }

/-- 第134条之一与《法释〔2022〕19号》第2至5条危险作业罪构成、行政责令前置及实害结果转化事实记录。 -/
@[legal_model] structure DangerousOperationsFacts where
  role : ProductionSubjectRole
  violatesSafetyManagementRules : FactStatus
  hasRealisticImminentDanger : FactStatus
  closesOrDestroysSafetyMonitoringAlarmLifesaving : FactStatus
  tampersConcealsOrDestroysSafetyData : FactStatus
  majorAccidentHazardExists : FactStatus
  regulatoryStopOrRectificationOrderIssued : FactStatus
  orderHasLegalBasisClearReasonableTerms : FactStatus
  actorCapableOfExecutingOrder : FactStatus
  refusalUnjustifiedIntentional : FactStatus
  refusalFabricatesHazardEliminated : FactStatus
  refusalByBriberyOrImproperMeans : FactStatus
  briberyConstitutesArt389Or393 : FactStatus
  lacksSafetyApprovalOrLicense : FactStatus
  highRiskSector : Option HighRiskOperationSector
  otherHighlyDangerousProductionActivity : FactStatus
  actualConsequences : AccidentConsequenceFacts
  targetHeavierCasualtyOffence : ProductionSafetyOffence

/-- 第134条之一第1项判定：关闭、破坏直接关系生产安全的监控、报警、防护、救生设备设施，或者篡改、隐瞒、销毁其相关数据信息。 -/
@[legal_model] def qualifiesArt134_1Prong1 :
    LegalModel (DangerousOperationsFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 134 1) "1.1"
        "（一）关闭、破坏直接关系生产安全的监控、报警、防护、救生设备、设施，或者篡改、隐瞒、销毁其相关数据、信息的；"
     methods := [.literal]
     conclusion := "关闭破坏直接关系生产安全的四类设备设施之一，或者篡改隐瞒销毁其相关数据信息的，成立第134条之一第1项行为。"
     scopeNote := "本项不以事先收到行政机关责令整改为前提。"
     externalFacts := ["涉案监控报警防护救生设备是否直接关系生产安全，以及是否存在关闭破坏或数据篡改销毁行为。"] },
   fun f =>
     f.closesOrDestroysSafetyMonitoringAlarmLifesaving.or
       f.tampersConcealsOrDestroysSafetyData⟩

/-- 《法释〔2022〕19号》第3条第1、3款：提取行为人已确证实施的“拒不执行”具体方式列表。 -/
@[legal_model] def classifyOrderRefusalManners :
    LegalModel (DangerousOperationsFacts → List OrderRefusalManner) :=
  ⟨{ source := ⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
        "2022-12-19", 3, "3"⟩,
        "认定是否属于“拒不执行”，应当综合考虑行政决定、命令是否具有法律、行政法规等依据，行政决定、命令的内容和期限要求是否明确、合理，行为人是否具有按照要求执行的能力等因素进行判断。"⟩
     supporting := [
       ⟨orderRefusalManners.reading.source, .relatedProvision,
        "第3条第1款三类拒不执行情形。"⟩]
     methods := [.literal, .systematic]
     conclusion := "仅在重大事故隐患、依法作出且内容期限明确合理的行政责令及行为人具备执行能力均成立时，输出对应的拒不执行具体方式。"
     scopeNote := "行政决定缺乏法律行政法规依据、要求不明确合理或行为人无执行能力的，不认定为拒不执行。" },
   fun f =>
     let gate :=
       f.majorAccidentHazardExists.and
         (f.regulatoryStopOrRectificationOrderIssued.and
           (f.orderHasLegalBasisClearReasonableTerms.and f.actorCapableOfExecutingOrder))
     if gate == .established then
       (if f.refusalUnjustifiedIntentional == .established then [.unjustifiedIntentionalNonExecution] else []) ++
       (if f.refusalFabricatesHazardEliminated == .established then [.fabricatingHazardEliminationToEvade] else []) ++
       (if f.refusalByBriberyOrImproperMeans == .established then [.briberyOrImproperMeansToEvade] else [])
     else []⟩

/-- 第134条之一第2项与《法释〔2022〕19号》第3条第1至3款：严格行政责令前置门禁下的第2项成立判定与行贿数罪并罚判定 `(第2项成立状态, 行贿数罪并罚状态)`。 -/
@[legal_model] def qualifiesArt134_1Prong2AndBriberyConcurrence :
    LegalModel (DangerousOperationsFacts → FactStatus × FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 134 1) "1.2"
        "（二）因存在重大事故隐患被依法责令停产停业、停止施工、停止使用有关设备、设施、场所或者立即采取排除危险的整改措施，而拒不执行的；"
     supporting := [
       ⟨orderRefusalManners.reading.source, .relatedProvision,
        "《法释〔2022〕19号》第3条第1款三类拒不执行方式。"⟩,
       ⟨⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
          "2022-12-19", 3, "2"⟩,
          "有前款第三项行为，同时构成刑法第三百八十九条行贿罪、第三百九十三条单位行贿罪等犯罪的，依照数罪并罚的规定处罚。"⟩,
        .relatedProvision, "第3条第2款行贿规避执行同时构成第389条或第393条犯罪的，数罪并罚。"⟩,
       ⟨classifyOrderRefusalManners.reading.source, .relatedProvision,
        "第3条第3款要求综合审查行政决定依据、内容期限明确合理性及行为人执行能力。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第134条之一第2项严格以存在重大事故隐患且已被各级政府或安监部门依法作出内容期限明确合理的停产停工停用或立即整改行政决定、行为人具备执行能力并实施三类拒不执行之一为必要条件；以行贿手段规避同时构成第389、393条犯罪的数罪并罚。"
     scopeNote := "未经行政机关依法作出上述责令决定的，即便存在重大事故隐患且未整改，亦绝不成立第134条之一第2项（若发生实害事故则另核第134条第2款冒险组织作业等罪）。"
     externalFacts := ["重大事故隐患认定、行政责令文书合法性与明确性、行为人执行能力、拒不执行手段及行贿犯罪构成事实。"] },
   fun f =>
     let prong2 :=
       f.majorAccidentHazardExists.and
         (f.regulatoryStopOrRectificationOrderIssued.and
           (f.orderHasLegalBasisClearReasonableTerms.and
             (f.actorCapableOfExecutingOrder.and
               (f.refusalUnjustifiedIntentional.or
                 (f.refusalFabricatesHazardEliminated.or f.refusalByBriberyOrImproperMeans)))))
     let briberyCumulative :=
       prong2.and (f.refusalByBriberyOrImproperMeans.and f.briberyConstitutesArt389Or393)
     (prong2, briberyCumulative)⟩

/-- 第134条之一第3项与《法释〔2022〕19号》第4条第2款：涉及安全生产的事项未经依法批准或者许可，擅自从事高度危险生产作业活动判定。 -/
@[legal_model] def qualifiesArt134_1Prong3 :
    LegalModel (DangerousOperationsFacts → FactStatus) :=
  ⟨{ source := highRiskOperationSectors.reading.source
     supporting := [
       ⟨⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
          "2022-12-19", 4, "2"⟩,
          "刑法第一百三十四条之一第三项规定的“危险物品”，依照安全生产法第一百一十七条的规定确定。"⟩,
        .relatedProvision, "危险物品范围依《安全生产法》第117条（易燃易爆物品、危险化学品、放射性物品等）确定。"⟩]
     methods := [.literal, .systematic]
     conclusion := "涉及安全生产事项未经依法批准或许可，且擅自从事矿山开采、金属冶炼、建筑施工、危险物品生产经营储存或其他高度危险生产作业活动的，成立第3项。"
     scopeNote := "非涉及安全生产的普通工商登记瑕疵不属于“涉及安全生产的事项未经依法批准或者许可”。"
     externalFacts := ["涉安全生产行政审批或许可状态，以及作业活动所属高危行业类别。"] },
   fun f =>
     f.lacksSafetyApprovalOrLicense.and
       ((FactStatus.ofBool f.highRiskSector.isSome).or
         f.otherHighlyDangerousProductionActivity)⟩

/-- 汇总第134条之一已确证触发的具体行为项列表。 -/
@[legal_model] def classifyTriggeredDangerousProngs :
    LegalModel (DangerousOperationsFacts → List DangerousOperationProng) :=
  ⟨{ source := ⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
        "2022-12-19", 4, "2"⟩,
        "刑法第一百三十四条之一第三项规定的“危险物品”，依照安全生产法第一百一十七条的规定确定。"⟩
     supporting := dangerousOperationProngs.reading.supporting
     methods := [.literal, .systematic]
     conclusion := "按第134条之一第1至3项各自三值确证结果输出已触发的危险作业行为项列表。"
     scopeNote := "是否最终定罪仍须结合主体适格、违反安全管理规定与现实危险要件及是否发生实害事故转化。" },
   fun f =>
     (if qualifiesArt134_1Prong1.expected f == .established then [.tamperingSafetyEquipmentOrData] else []) ++
     (if (qualifiesArt134_1Prong2AndBriberyConcurrence.expected f).1 == .established then
        [.refusingRegulatoryStopOrRectificationOrder] else []) ++
     (if qualifiesArt134_1Prong3.expected f == .established then [.unlicensedHighRiskOperation] else [])⟩

/-- 第134条之一危险作业罪完整入罪三值判定：适格主体 + 违反有关安全管理规定 + 三项法定行为之一 + 具有发生重大伤亡事故或其他严重后果的现实危险（无须发生实害伤亡损失）。 -/
@[legal_model] def qualifiesArt134_1DangerousOperations :
    LegalModel (DangerousOperationsFacts → FactStatus) :=
  ⟨{ source := dangerousOperationProngs.reading.source
     supporting := dangerousOperationProngs.reading.supporting ++
       [⟨subjectEligibleForOffence.reading.source, .relatedProvision,
         "《法释〔2022〕19号》第2条界定危险作业罪主体涵盖四类组织指挥管理实控投资人员及直接从事生产作业人员。"⟩]
     methods := [.literal, .systematic]
     conclusion := "适格主体在生产、作业中违反有关安全管理规定，具备第1至3项行为之一，且具有发生重大伤亡事故或者其他严重后果的现实危险时，构成危险作业罪（处一年以下有期徒刑、拘役或者管制）。"
     scopeNote := "若欠缺“具有发生重大伤亡事故或者其他严重后果的现实危险”，不构成本罪；若已实际发生重大伤亡事故或严重后果，依《法释〔2022〕19号》第5条转按实害重罪处断。"
     externalFacts := ["行为人岗位职责、违反安全管理规定事实、三项高危行为及现实危险专业评估。"] },
   fun f =>
     let subj := FactStatus.ofBool (subjectEligibleForOffence.expected .dangerousOperations134_1 f.role)
     let anyProng :=
       (qualifiesArt134_1Prong1.expected f).or
         (((qualifiesArt134_1Prong2AndBriberyConcurrence.expected f).1).or
           (qualifiesArt134_1Prong3.expected f))
     subj.and (f.violatesSafetyManagementRules.and (anyProng.and f.hasRealisticImminentDanger))⟩

/-- 《法释〔2022〕19号》第5条：危险作业罪（0..12个月）同实际发生重大伤亡事故或严重后果时向第134条、第135至139条较重实害罪名的转化/竞合路由。 -/
@[legal_model] def routeArt134_1OrActualCasualtyShift :
    LegalModel (DangerousOperationsFacts → Option ProductionSentenceBand) :=
  ⟨{ source := ⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
        "2022-12-19", 5, "1"⟩,
        "在生产、作业中违反有关安全管理的规定，有刑法第一百三十四条之一规定情形之一，因而发生重大伤亡事故或者造成其他严重后果，构成刑法第一百三十四条、第一百三十五条至第一百三十九条等规定的重大责任事故罪、重大劳动安全事故罪、危险物品肇事罪、工程重大安全事故罪等犯罪的，依照该规定定罪处罚。"⟩
     supporting := [
       ⟨dangerousOperationProngs.reading.source, .relatedProvision,
        "未造成重大伤亡事故或严重后果实害但具备现实危险时，适用第134条之一（一年以下有期徒刑、拘役或管制）。"⟩,
       ⟨accidentSeverityTiers.reading.source, .relatedProvision,
        "实际造成1死/3重伤/100万元直接经济损失等重大后果时达到实害罪名入罪标准。"⟩,
       ⟨routeAccidentSentenceBand.reading.source, .relatedProvision,
        "转入第134条、第135至139条对应实害罪名的基本档或加重档量刑幅度。"⟩]
     methods := [.literal, .systematic]
     conclusion := "实施第134条之一行为因而发生重大伤亡事故或其他严重后果且满足目标实害罪名主体与结果档位的，依第5条转按该较重实害罪名定罪处罚；未达实害结果门槛但满足第134条之一现实危险构成的，定危险作业罪（0..12个月，无罚金）。"
     scopeNote := "目标实害罪名为第138条时仍须满足人身伤亡要件，此处按通用或目标实害罪名路由表匹配。" },
   fun f =>
     let anyProng :=
       (qualifiesArt134_1Prong1.expected f).or
         (((qualifiesArt134_1Prong2AndBriberyConcurrence.expected f).1).or
           (qualifiesArt134_1Prong3.expected f))
     let baseConduct := (f.violatesSafetyManagementRules.and anyProng) == .established
     let targetTier? :=
       if f.targetHeavierCasualtyOffence == .educationalFacilities138 then
         if qualifiesArt138AggravatedConsequence.expected f.actualConsequences == .established then
           some .aggravatedEspeciallyEgregious
         else if qualifiesArt138BasicConsequence.expected f.actualConsequences == .established then
           some .basicSeriousConsequence
         else none
       else evaluateStandardAccidentTier.expected f.actualConsequences
     match baseConduct, subjectEligibleForOffence.expected f.targetHeavierCasualtyOffence f.role, targetTier? with
     | true, true, some tier =>
       match routeAccidentSentenceBand.expected f.targetHeavierCasualtyOffence tier with
       | some heavierBand => some heavierBand
       | none =>
         if qualifiesArt134_1DangerousOperations.expected f == .established then
           some ⟨.dangerousOperations134_1, .upToOneYearDetentionOrSurveillance, .noFine⟩
         else none
     | _, _, _ =>
       if qualifiesArt134_1DangerousOperations.expected f == .established then
         some ⟨.dangerousOperations134_1, .upToOneYearDetentionOrSurveillance, .noFine⟩
       else none⟩

/-- 《法释〔2022〕19号》第10、11条危险作业积极排险悔改认罪认罚与行刑反向移送事实记录。 -/
@[legal_model] structure Art134_1HazardEliminationLeniencyFacts where
  commitsArt134_1Conduct : FactStatus
  activelyCooperatesToEliminateHazard : FactStatus
  showsGenuineRepentance : FactStatus
  pleadsGuiltyAndAcceptsPunishment : FactStatus
  minorCrimeNoPenaltyNeeded : FactStatus
  significantlyMinorLittleHarm : FactStatus
  needsAdminPenaltyOrDisciplinarySanction : FactStatus

/-- 《法释〔2022〕19号》第10、11条三阶排险从宽/出罪处置与被不起诉或免予刑事处罚后的行政/政务处分移送判定。 -/
@[legal_model] def evaluateFashi2022Arts10And11Leniency :
    LegalModel (Art134_1HazardEliminationLeniencyFacts → Option HazardEliminationDisposition × Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
        "2022-12-19", 11, "1"⟩,
        "有本解释规定的行为，被不起诉或者免予刑事处罚，需要给予行政处罚、政务处分或者其他处分的，依法移送有关主管机关处理。"⟩
     supporting := [
       ⟨hazardEliminationDispositions.reading.source, .relatedProvision,
        "第10条规定积极配合排险、确有悔改表现、认罪认罚的三阶从宽、不起诉/免罚及显著轻微不作为犯罪处理规则。"⟩]
     methods := [.literal, .systematic]
     conclusion := "有第134条之一行为但情节显著轻微危害不大的不作为犯罪处理；积极配合排险、确有悔改表现且认罪认罚的，犯罪情节轻微不需要判处刑罚时可不起诉或免予刑事处罚（需给予行政处罚或政务处分的依法移送有关主管机关），否则可依法从宽处罚。"
     scopeNote := "已发生重大伤亡事故转入实害重罪的不适用第134条之一专门轻微出罪条款，而适用《法释〔2015〕22号》第13条事后抢救赔偿酌情从轻规则。" },
   fun f =>
     if f.commitsArt134_1Conduct == .established then
       if f.significantlyMinorLittleHarm == .established then
         (some .notTreatedAsCrime, false)
       else if (f.activelyCooperatesToEliminateHazard.and
                 (f.showsGenuineRepentance.and f.pleadsGuiltyAndAcceptsPunishment)) == .established then
         if f.minorCrimeNoPenaltyNeeded == .established then
           (some .nonProsecutionOrPenaltyExemption,
            f.needsAdminPenaltyOrDisciplinarySanction == .established)
         else
           (some .lenientPunishment, false)
       else (none, false)
     else (none, false)⟩

theorem art134_1_dangerousOperations_conviction_iff_zeroCasualty_and_realisticDanger_gate :
    (∀ f : DangerousOperationsFacts,
      qualifiesArt134_1DangerousOperations.expected f = .established ↔
        subjectEligibleForOffence.expected .dangerousOperations134_1 f.role = true ∧
        f.violatesSafetyManagementRules = .established ∧
        (qualifiesArt134_1Prong1.expected f = .established ∨
         (qualifiesArt134_1Prong2AndBriberyConcurrence.expected f).1 = .established ∨
         qualifiesArt134_1Prong3.expected f = .established) ∧
        f.hasRealisticImminentDanger = .established) ∧
    (∀ f : DangerousOperationsFacts,
      f.hasRealisticImminentDanger = .negated →
      qualifiesArt134_1DangerousOperations.expected f = .negated) ∧
    routeArt134_1OrActualCasualtyShift.expected
      { role := .directOperationWorker
        violatesSafetyManagementRules := .established
        hasRealisticImminentDanger := .established
        closesOrDestroysSafetyMonitoringAlarmLifesaving := .established
        tampersConcealsOrDestroysSafetyData := .negated
        majorAccidentHazardExists := .negated
        regulatoryStopOrRectificationOrderIssued := .negated
        orderHasLegalBasisClearReasonableTerms := .negated
        actorCapableOfExecutingOrder := .negated
        refusalUnjustifiedIntentional := .negated
        refusalFabricatesHazardEliminated := .negated
        refusalByBriberyOrImproperMeans := .negated
        briberyConstitutesArt389Or393 := .negated
        lacksSafetyApprovalOrLicense := .negated
        highRiskSector := none
        otherHighlyDangerousProductionActivity := .negated
        actualConsequences := ⟨0, 0, 0, .negated, .negated, .negated, .negated⟩
        targetHeavierCasualtyOffence := .majorLiabilityAccident134Para1 } =
      some ⟨.dangerousOperations134_1, .upToOneYearDetentionOrSurveillance, .noFine⟩ := by
  refine ⟨?_, ?_, by decide⟩
  · intro f
    dsimp only [qualifiesArt134_1DangerousOperations]
    simp only [FactStatus.and_eq_established_iff, or_established_iff]
    cases subjectEligibleForOffence.expected .dangerousOperations134_1 f.role <;>
      simp [FactStatus.ofBool]
  · intro f hNoDanger
    dsimp only [qualifiesArt134_1DangerousOperations]
    simp only [and_negated_iff]
    right; right; right; exact hNoDanger

theorem art134_1_prong2_strict_administrativeOrder_gate_and_bribery_cumulative
    (f : DangerousOperationsFacts) :
    ((qualifiesArt134_1Prong2AndBriberyConcurrence.expected f).1 = .established ↔
      f.majorAccidentHazardExists = .established ∧
      f.regulatoryStopOrRectificationOrderIssued = .established ∧
      f.orderHasLegalBasisClearReasonableTerms = .established ∧
      f.actorCapableOfExecutingOrder = .established ∧
      (f.refusalUnjustifiedIntentional = .established ∨
       f.refusalFabricatesHazardEliminated = .established ∨
       f.refusalByBriberyOrImproperMeans = .established)) ∧
    (f.regulatoryStopOrRectificationOrderIssued = .negated →
      (qualifiesArt134_1Prong2AndBriberyConcurrence.expected f).1 = .negated ∧
      classifyOrderRefusalManners.expected f = []) ∧
    (.unjustifiedIntentionalNonExecution ∈ classifyOrderRefusalManners.expected f ↔
      f.majorAccidentHazardExists = .established ∧
      f.regulatoryStopOrRectificationOrderIssued = .established ∧
      f.orderHasLegalBasisClearReasonableTerms = .established ∧
      f.actorCapableOfExecutingOrder = .established ∧
      f.refusalUnjustifiedIntentional = .established) ∧
    (.fabricatingHazardEliminationToEvade ∈ classifyOrderRefusalManners.expected f ↔
      f.majorAccidentHazardExists = .established ∧
      f.regulatoryStopOrRectificationOrderIssued = .established ∧
      f.orderHasLegalBasisClearReasonableTerms = .established ∧
      f.actorCapableOfExecutingOrder = .established ∧
      f.refusalFabricatesHazardEliminated = .established) ∧
    (.briberyOrImproperMeansToEvade ∈ classifyOrderRefusalManners.expected f ↔
      f.majorAccidentHazardExists = .established ∧
      f.regulatoryStopOrRectificationOrderIssued = .established ∧
      f.orderHasLegalBasisClearReasonableTerms = .established ∧
      f.actorCapableOfExecutingOrder = .established ∧
      f.refusalByBriberyOrImproperMeans = .established) ∧
    ((qualifiesArt134_1Prong2AndBriberyConcurrence.expected f).2 = .established ↔
      (qualifiesArt134_1Prong2AndBriberyConcurrence.expected f).1 = .established ∧
      f.refusalByBriberyOrImproperMeans = .established ∧
      f.briberyConstitutesArt389Or393 = .established) ∧
    (qualifiesArt134_1Prong3.expected f = .established ↔
      f.lacksSafetyApprovalOrLicense = .established ∧
      (f.highRiskSector.isSome = true ∨
       f.otherHighlyDangerousProductionActivity = .established)) ∧
    (.tamperingSafetyEquipmentOrData ∈ classifyTriggeredDangerousProngs.expected f ↔
      f.closesOrDestroysSafetyMonitoringAlarmLifesaving = .established ∨
      f.tampersConcealsOrDestroysSafetyData = .established) ∧
    (.refusingRegulatoryStopOrRectificationOrder ∈ classifyTriggeredDangerousProngs.expected f ↔
      (qualifiesArt134_1Prong2AndBriberyConcurrence.expected f).1 = .established) ∧
    (.unlicensedHighRiskOperation ∈ classifyTriggeredDangerousProngs.expected f ↔
      qualifiesArt134_1Prong3.expected f = .established) := by
  let gate := f.majorAccidentHazardExists.and
    (f.regulatoryStopOrRectificationOrderIssued.and
      (f.orderHasLegalBasisClearReasonableTerms.and f.actorCapableOfExecutingOrder))
  have hGateIff : gate = .established ↔
      f.majorAccidentHazardExists = .established ∧
      f.regulatoryStopOrRectificationOrderIssued = .established ∧
      f.orderHasLegalBasisClearReasonableTerms = .established ∧
      f.actorCapableOfExecutingOrder = .established := by
    dsimp only [gate]
    simp only [FactStatus.and_eq_established_iff]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · dsimp only [qualifiesArt134_1Prong2AndBriberyConcurrence]
    simp only [FactStatus.and_eq_established_iff, or_established_iff]
  · intro hNoOrder
    constructor
    · dsimp only [qualifiesArt134_1Prong2AndBriberyConcurrence]
      simp only [and_negated_iff]
      right; left; exact hNoOrder
    · dsimp only [classifyOrderRefusalManners]
      have hGateNeg :
          (f.majorAccidentHazardExists.and
            (f.regulatoryStopOrRectificationOrderIssued.and
              (f.orderHasLegalBasisClearReasonableTerms.and f.actorCapableOfExecutingOrder))) = .negated := by
        rw [hNoOrder]
        cases f.majorAccidentHazardExists <;> rfl
      rw [hGateNeg]
      rfl
  · change OrderRefusalManner.unjustifiedIntentionalNonExecution ∈
      (if gate == .established then
        (if f.refusalUnjustifiedIntentional == .established then [OrderRefusalManner.unjustifiedIntentionalNonExecution] else []) ++
        (if f.refusalFabricatesHazardEliminated == .established then [OrderRefusalManner.fabricatingHazardEliminationToEvade] else []) ++
        (if f.refusalByBriberyOrImproperMeans == .established then [OrderRefusalManner.briberyOrImproperMeansToEvade] else [])
       else []) ↔ _
    have hRhs : (f.majorAccidentHazardExists = .established ∧
        f.regulatoryStopOrRectificationOrderIssued = .established ∧
        f.orderHasLegalBasisClearReasonableTerms = .established ∧
        f.actorCapableOfExecutingOrder = .established ∧
        f.refusalUnjustifiedIntentional = .established) ↔
        (gate = .established ∧ f.refusalUnjustifiedIntentional = .established) := by
      rw [hGateIff]; simp only [and_assoc]
    rw [hRhs]
    cases gate <;> cases f.refusalUnjustifiedIntentional <;>
      cases f.refusalFabricatesHazardEliminated <;> cases f.refusalByBriberyOrImproperMeans <;> decide
  · change OrderRefusalManner.fabricatingHazardEliminationToEvade ∈
      (if gate == .established then
        (if f.refusalUnjustifiedIntentional == .established then [OrderRefusalManner.unjustifiedIntentionalNonExecution] else []) ++
        (if f.refusalFabricatesHazardEliminated == .established then [OrderRefusalManner.fabricatingHazardEliminationToEvade] else []) ++
        (if f.refusalByBriberyOrImproperMeans == .established then [OrderRefusalManner.briberyOrImproperMeansToEvade] else [])
       else []) ↔ _
    have hRhs : (f.majorAccidentHazardExists = .established ∧
        f.regulatoryStopOrRectificationOrderIssued = .established ∧
        f.orderHasLegalBasisClearReasonableTerms = .established ∧
        f.actorCapableOfExecutingOrder = .established ∧
        f.refusalFabricatesHazardEliminated = .established) ↔
        (gate = .established ∧ f.refusalFabricatesHazardEliminated = .established) := by
      rw [hGateIff]; simp only [and_assoc]
    rw [hRhs]
    cases gate <;> cases f.refusalUnjustifiedIntentional <;>
      cases f.refusalFabricatesHazardEliminated <;> cases f.refusalByBriberyOrImproperMeans <;> decide
  · change OrderRefusalManner.briberyOrImproperMeansToEvade ∈
      (if gate == .established then
        (if f.refusalUnjustifiedIntentional == .established then [OrderRefusalManner.unjustifiedIntentionalNonExecution] else []) ++
        (if f.refusalFabricatesHazardEliminated == .established then [OrderRefusalManner.fabricatingHazardEliminationToEvade] else []) ++
        (if f.refusalByBriberyOrImproperMeans == .established then [OrderRefusalManner.briberyOrImproperMeansToEvade] else [])
       else []) ↔ _
    have hRhs : (f.majorAccidentHazardExists = .established ∧
        f.regulatoryStopOrRectificationOrderIssued = .established ∧
        f.orderHasLegalBasisClearReasonableTerms = .established ∧
        f.actorCapableOfExecutingOrder = .established ∧
        f.refusalByBriberyOrImproperMeans = .established) ↔
        (gate = .established ∧ f.refusalByBriberyOrImproperMeans = .established) := by
      rw [hGateIff]; simp only [and_assoc]
    rw [hRhs]
    cases gate <;> cases f.refusalUnjustifiedIntentional <;>
      cases f.refusalFabricatesHazardEliminated <;> cases f.refusalByBriberyOrImproperMeans <;> decide
  · dsimp only [qualifiesArt134_1Prong2AndBriberyConcurrence]
    simp only [FactStatus.and_eq_established_iff, and_assoc]
  · dsimp only [qualifiesArt134_1Prong3]
    simp only [FactStatus.and_eq_established_iff, or_established_iff]
    cases f.highRiskSector.isSome <;> simp [FactStatus.ofBool]
  · let p1 := qualifiesArt134_1Prong1.expected f
    let p2 := (qualifiesArt134_1Prong2AndBriberyConcurrence.expected f).1
    let p3 := qualifiesArt134_1Prong3.expected f
    have hp1 : p1 = .established ↔
        f.closesOrDestroysSafetyMonitoringAlarmLifesaving = .established ∨
        f.tampersConcealsOrDestroysSafetyData = .established :=
      or_established_iff _ _
    change DangerousOperationProng.tamperingSafetyEquipmentOrData ∈
      ((if p1 == .established then [DangerousOperationProng.tamperingSafetyEquipmentOrData] else []) ++
       (if p2 == .established then [DangerousOperationProng.refusingRegulatoryStopOrRectificationOrder] else []) ++
       (if p3 == .established then [DangerousOperationProng.unlicensedHighRiskOperation] else [])) ↔ _
    rw [← hp1]
    cases p1 <;> cases p2 <;> cases p3 <;> decide
  · let p1 := qualifiesArt134_1Prong1.expected f
    let p2 := (qualifiesArt134_1Prong2AndBriberyConcurrence.expected f).1
    let p3 := qualifiesArt134_1Prong3.expected f
    change DangerousOperationProng.refusingRegulatoryStopOrRectificationOrder ∈
      ((if p1 == .established then [DangerousOperationProng.tamperingSafetyEquipmentOrData] else []) ++
       (if p2 == .established then [DangerousOperationProng.refusingRegulatoryStopOrRectificationOrder] else []) ++
       (if p3 == .established then [DangerousOperationProng.unlicensedHighRiskOperation] else [])) ↔ p2 = .established
    cases p1 <;> cases p2 <;> cases p3 <;> decide
  · let p1 := qualifiesArt134_1Prong1.expected f
    let p2 := (qualifiesArt134_1Prong2AndBriberyConcurrence.expected f).1
    let p3 := qualifiesArt134_1Prong3.expected f
    change DangerousOperationProng.unlicensedHighRiskOperation ∈
      ((if p1 == .established then [DangerousOperationProng.tamperingSafetyEquipmentOrData] else []) ++
       (if p2 == .established then [DangerousOperationProng.refusingRegulatoryStopOrRectificationOrder] else []) ++
       (if p3 == .established then [DangerousOperationProng.unlicensedHighRiskOperation] else [])) ↔ p3 = .established
    cases p1 <;> cases p2 <;> cases p3 <;> decide

theorem fashi2022Art5_actualMajorCasualty_shifts_art134_1_to_heavierOffence :
    let baseUnlicensedMine : DangerousOperationsFacts :=
      { role := .actualController
        violatesSafetyManagementRules := .established
        hasRealisticImminentDanger := .established
        closesOrDestroysSafetyMonitoringAlarmLifesaving := .negated
        tampersConcealsOrDestroysSafetyData := .negated
        majorAccidentHazardExists := .negated
        regulatoryStopOrRectificationOrderIssued := .negated
        orderHasLegalBasisClearReasonableTerms := .negated
        actorCapableOfExecutingOrder := .negated
        refusalUnjustifiedIntentional := .negated
        refusalFabricatesHazardEliminated := .negated
        refusalByBriberyOrImproperMeans := .negated
        briberyConstitutesArt389Or393 := .negated
        lacksSafetyApprovalOrLicense := .established
        highRiskSector := some .mineExtraction
        otherHighlyDangerousProductionActivity := .negated
        actualConsequences := ⟨0, 2, 99_999_999, .established, .negated, .negated, .negated⟩
        targetHeavierCasualtyOffence := .majorLiabilityAccident134Para1 }
    routeArt134_1OrActualCasualtyShift.expected baseUnlicensedMine =
      some ⟨.dangerousOperations134_1, .upToOneYearDetentionOrSurveillance, .noFine⟩ ∧
    routeArt134_1OrActualCasualtyShift.expected
      { baseUnlicensedMine with
        actualConsequences := ⟨1, 0, 0, .established, .negated, .negated, .negated⟩ } =
      some ⟨.majorLiabilityAccident134Para1, .upToThreeYearsOrDetention, .noFine⟩ ∧
    routeArt134_1OrActualCasualtyShift.expected
      { baseUnlicensedMine with
        actualConsequences := ⟨3, 0, 0, .established, .negated, .negated, .negated⟩
        targetHeavierCasualtyOffence := .forcedOrRecklessOrg134Para2 } =
      some ⟨.forcedOrRecklessOrg134Para2, .fiveYearsOrMoreFixedTerm, .noFine⟩ ∧
    routeArt134_1OrActualCasualtyShift.expected
      { baseUnlicensedMine with
        highRiskSector := some .buildingConstruction
        actualConsequences := ⟨0, 0, 100_000_000, .established, .negated, .negated, .negated⟩
        targetHeavierCasualtyOffence := .engineeringQuality137 } =
      some ⟨.engineeringQuality137, .upToFiveYearsOrDetention, .mandatoryConcurrentFine⟩ ∧
    routeArt134_1OrActualCasualtyShift.expected
      { baseUnlicensedMine with
        actualConsequences := ⟨0, 0, 500_000_000, .established, .negated, .negated, .negated⟩
        targetHeavierCasualtyOffence := .educationalFacilities138 } =
      some ⟨.dangerousOperations134_1, .upToOneYearDetentionOrSurveillance, .noFine⟩ ∧
    routeArt134_1OrActualCasualtyShift.expected
      { baseUnlicensedMine with
        actualConsequences := ⟨1, 0, 500_000_000, .established, .negated, .negated, .negated⟩
        targetHeavierCasualtyOffence := .educationalFacilities138 } =
      some ⟨.educationalFacilities138, .threeToSevenYearsFixedTerm, .noFine⟩ := by
  decide

theorem fashi2022Arts10And11_hazardElimination_leniency_exemption_and_adminTransfer_iff
    (f : Art134_1HazardEliminationLeniencyFacts) :
    ((evaluateFashi2022Arts10And11Leniency.expected f).1 = some .notTreatedAsCrime ↔
      f.commitsArt134_1Conduct = .established ∧
      f.significantlyMinorLittleHarm = .established) ∧
    ((evaluateFashi2022Arts10And11Leniency.expected f).1 = some .nonProsecutionOrPenaltyExemption ↔
      f.commitsArt134_1Conduct = .established ∧
      f.significantlyMinorLittleHarm ≠ .established ∧
      f.activelyCooperatesToEliminateHazard = .established ∧
      f.showsGenuineRepentance = .established ∧
      f.pleadsGuiltyAndAcceptsPunishment = .established ∧
      f.minorCrimeNoPenaltyNeeded = .established) ∧
    ((evaluateFashi2022Arts10And11Leniency.expected f).1 = some .lenientPunishment ↔
      f.commitsArt134_1Conduct = .established ∧
      f.significantlyMinorLittleHarm ≠ .established ∧
      f.activelyCooperatesToEliminateHazard = .established ∧
      f.showsGenuineRepentance = .established ∧
      f.pleadsGuiltyAndAcceptsPunishment = .established ∧
      f.minorCrimeNoPenaltyNeeded ≠ .established) ∧
    ((evaluateFashi2022Arts10And11Leniency.expected f).2 = true ↔
      (evaluateFashi2022Arts10And11Leniency.expected f).1 = some .nonProsecutionOrPenaltyExemption ∧
      f.needsAdminPenaltyOrDisciplinarySanction = .established) := by
  let coop3 := f.activelyCooperatesToEliminateHazard.and
    (f.showsGenuineRepentance.and f.pleadsGuiltyAndAcceptsPunishment)
  let res : Option HazardEliminationDisposition × Bool :=
    if f.commitsArt134_1Conduct == .established then
      if f.significantlyMinorLittleHarm == .established then
        (some .notTreatedAsCrime, false)
      else if coop3 == .established then
        if f.minorCrimeNoPenaltyNeeded == .established then
          (some .nonProsecutionOrPenaltyExemption,
           f.needsAdminPenaltyOrDisciplinarySanction == .established)
        else (some .lenientPunishment, false)
      else (none, false)
    else (none, false)
  have hCoop : coop3 = .established ↔
      f.activelyCooperatesToEliminateHazard = .established ∧
      f.showsGenuineRepentance = .established ∧
      f.pleadsGuiltyAndAcceptsPunishment = .established := by
    dsimp only [coop3]
    simp only [FactStatus.and_eq_established_iff]
  have hRes : evaluateFashi2022Arts10And11Leniency.expected f = res := rfl
  rw [hRes]
  have h2 : (f.commitsArt134_1Conduct = .established ∧
      f.significantlyMinorLittleHarm ≠ .established ∧
      f.activelyCooperatesToEliminateHazard = .established ∧
      f.showsGenuineRepentance = .established ∧
      f.pleadsGuiltyAndAcceptsPunishment = .established ∧
      f.minorCrimeNoPenaltyNeeded = .established) ↔
      (f.commitsArt134_1Conduct = .established ∧
      f.significantlyMinorLittleHarm ≠ .established ∧
      coop3 = .established ∧
      f.minorCrimeNoPenaltyNeeded = .established) := by
    rw [hCoop]; simp only [and_assoc]
  have h3 : (f.commitsArt134_1Conduct = .established ∧
      f.significantlyMinorLittleHarm ≠ .established ∧
      f.activelyCooperatesToEliminateHazard = .established ∧
      f.showsGenuineRepentance = .established ∧
      f.pleadsGuiltyAndAcceptsPunishment = .established ∧
      f.minorCrimeNoPenaltyNeeded ≠ .established) ↔
      (f.commitsArt134_1Conduct = .established ∧
      f.significantlyMinorLittleHarm ≠ .established ∧
      coop3 = .established ∧
      f.minorCrimeNoPenaltyNeeded ≠ .established) := by
    rw [hCoop]; simp only [and_assoc]
  rw [h2, h3]
  dsimp only [res]
  cases f.commitsArt134_1Conduct <;> cases f.significantlyMinorLittleHarm <;>
    cases coop3 <;> cases f.minorCrimeNoPenaltyNeeded <;>
    cases f.needsAdminPenaltyOrDisciplinarySanction <;> decide

/-! ## 六、缓刑法定禁区、考验期禁止令与第37条之一职业禁止双轨及第229条安全评价中介犯罪（《法释〔2015〕22号》第16条 × 《法释〔2022〕19号》第6至9条） -/

/-- 《刑法》第72条第1款符合缓刑实质条件时“应当宣告缓刑”的三类特殊主体。 -/
@[legal_model, legal_non_action] inductive ProbationMandatoryCategory where
  | minorUnder18
  | pregnantWoman
  | seniorAtLeast75
  deriving DecidableEq, Repr

@[legal_model] def probationMandatoryCategories :
    LegalModel (List ProbationMandatoryCategory) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 72 "1"
        "对于被判处拘役、三年以下有期徒刑的犯罪分子，同时符合下列条件的，可以宣告缓刑，对其中不满十八周岁的人、怀孕的妇女和已满七十五周岁的人，应当宣告缓刑："
     methods := [.literal]
     conclusion := "被判处拘役或三年以下有期徒刑且同时具备四项缓刑实质条件时，不满十八周岁的人、怀孕的妇女和已满七十五周岁的人三类主体应当宣告缓刑。"
     scopeNote := "宣告刑超过三年（36个月）有期徒刑的，三类主体亦无权适用缓刑。" },
   [.minorUnder18, .pregnantWoman, .seniorAtLeast75]⟩

@[legal_model] def probationMandatoryCategoryTerms :
    LegalModel.EnumerationMapping probationMandatoryCategories :=
  { entries := [
      ("不满十八周岁的人", [.minorUnder18]),
      ("怀孕的妇女", [.pregnantWoman]),
      ("已满七十五周岁的人", [.seniorAtLeast75])] }

/-- 《法释〔2015〕22号》第16条与《刑法》第37条之一第1款规定的安全生产职业禁止两类法定起算终局日。 -/
@[legal_model, legal_non_action] inductive OccupationalBanStartAnchor where
  | sentenceExecutionCompletedDate
  | paroleDate
  deriving DecidableEq, Repr

@[legal_model] def occupationalBanStartAnchors :
    LegalModel (List OccupationalBanStartAnchor) :=
  ⟨{ source := ⟨⟨.pending "fashi_2015_22" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释",
        "2015-12-16", 16, "1"⟩,
        "对于实施危害生产安全犯罪适用缓刑的犯罪分子，可以根据犯罪情况，禁止其在缓刑考验期限内从事与安全生产相关联的特定活动；对于被判处刑罚的犯罪分子，可以根据犯罪情况和预防再犯罪的需要，禁止其自刑罚执行完毕之日或者假释之日起三年至五年内从事与安全生产相关的职业。"⟩
     methods := [.literal]
     conclusion := "《法释〔2015〕22号》第16条后段明示安全生产职业禁止（三年至五年）自刑罚执行完毕之日或者假释之日起计算，与前段缓刑考验期限内特定活动禁止令双轨衔接。"
     scopeNote := "缓刑考验期满原判刑罚不再执行同职业禁止起算锚点的体系衔接另见量刑衔接专题模块。" },
   [.sentenceExecutionCompletedDate, .paroleDate]⟩

@[legal_model] def occupationalBanStartAnchorTerms :
    LegalModel.EnumerationMapping occupationalBanStartAnchors :=
  { entries := [
      ("刑罚执行完毕之日", [.sentenceExecutionCompletedDate]),
      ("假释之日", [.paroleDate])] }

/-- 危害生产安全犯罪缓刑适格性、缓刑考验期内禁止令与刑满/假释后三至五年（36..60个月）职业禁止核验事实记录。 -/
@[legal_model] structure ProductionProbationAndBanFacts where
  isCriminalDetention : Bool
  isPublicSurveillance : Bool
  pronouncedCustodyMonths : Nat
  minorCrimeCircumstances : FactStatus
  repentanceShown : FactStatus
  noReoffendingRisk : FactStatus
  noMajorAdverseCommunityImpact : FactStatus
  mandatoryCategory : Option ProbationMandatoryCategory
  sentencedToCriminalPenalty : FactStatus
  needsProbationSafetyActivityRestraint : FactStatus
  needsPostCustodyReoffendingPrevention : FactStatus
  proposedOccupationalBanMonths : Nat
  banStartAnchor : Option OccupationalBanStartAnchor

/-- 危害生产安全犯罪缓刑适格、必宣告缓刑、缓刑考验期特定活动禁止令与36至60个月安全生产职业禁止评估结果。 -/
@[legal_model] structure ProductionProbationAndBanOutcome where
  probationEligible : FactStatus
  probationMandatory : FactStatus
  probationRestrainingOrderValid : FactStatus
  postCustodyOccupationalBanValid : FactStatus
  deriving DecidableEq, Repr

/-- 《法释〔2015〕22号》第16条联读《刑法》第72条（第1、2款）与第37条之一第1款：缓刑适用门禁、考验期安全生产特定活动禁止令与刑满/假释后36至60个月职业禁止双轨核验。 -/
@[legal_model] def evaluateProductionProbationAndOccupationalBan :
    LegalModel (ProductionProbationAndBanFacts → ProductionProbationAndBanOutcome) :=
  ⟨{ source := occupationalBanStartAnchors.reading.source
     supporting := [
       ⟨probationMandatoryCategories.reading.source, .relatedProvision,
        "《刑法》第72条第1款限定缓刑对象为被判处拘役（1..6个月）或三年以下有期徒刑（6..36个月）的犯罪分子。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 72 "1.1" "（一）犯罪情节较轻；",
        .relatedProvision, "缓刑实质要件一：犯罪情节较轻（情节特别恶劣或后果特别严重等不符合此要件时排除缓刑）。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 72 "1.2" "（二）有悔罪表现；",
        .relatedProvision, "缓刑实质要件二：有悔罪表现。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 72 "1.3" "（三）没有再犯罪的危险；",
        .relatedProvision, "缓刑实质要件三：没有再犯罪的危险。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 72 "1.4" "（四）宣告缓刑对所居住社区没有重大不良影响。",
        .relatedProvision, "缓刑实质要件四：对所居住社区没有重大不良影响。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 72 "2"
        "宣告缓刑，可以根据犯罪情况，同时禁止犯罪分子在缓刑考验期限内从事特定活动，进入特定区域、场所，接触特定的人。",
        .relatedProvision, "第72条第2款缓刑考验期限内禁止令。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 37 1) "1"
        "因利用职业便利实施犯罪，或者实施违背职业要求的特定义务的犯罪被判处刑罚的，人民法院可以根据犯罪情况和预防再犯罪的需要，禁止其自刑罚执行完毕之日或者假释之日起从事相关职业，期限为三年至五年。",
        .relatedProvision, "第37条之一第1款三至五年（36..60个月）职业禁止。"⟩]
     methods := [.literal, .systematic]
     conclusion := "（1）缓刑严格要求非管制刑、拘役1至6个月或有期徒刑6至36个月且同时具备四项实质条件（故第134条第2款加重档60..180个月、第137条加重档60..120个月及一切超过36个月宣告刑或欠缺犯罪情节较轻/无再犯危险的情形一律禁止缓刑）；（2）适用缓刑的可在考验期内禁止从事安全生产相关特定活动；（3）被判处刑罚且有预防再犯罪需要的可自刑罚执行完毕或假释之日起禁止从事安全生产相关职业36至60个月。"
     scopeNote := "免予刑事处罚者不满足“被判处刑罚”前提，不适用第37条之一职业禁止。"
     externalFacts := ["宣告刑种与整月刑期、第72条四项缓刑实质条件、预防再犯罪需要及拟宣告职业禁止月数。"] },
   fun f =>
     let termOk :=
       !f.isPublicSurveillance &&
         (if f.isCriminalDetention then
            decide (1 ≤ f.pronouncedCustodyMonths ∧ f.pronouncedCustodyMonths ≤ 6)
          else
            decide (6 ≤ f.pronouncedCustodyMonths ∧ f.pronouncedCustodyMonths ≤ 36))
     let fourConds :=
       f.minorCrimeCircumstances.and
         (f.repentanceShown.and
           (f.noReoffendingRisk.and f.noMajorAdverseCommunityImpact))
     let probEligible := (FactStatus.ofBool termOk).and fourConds
     let probMandatory := probEligible.and (FactStatus.ofBool f.mandatoryCategory.isSome)
     let probRestraint := probEligible.and f.needsProbationSafetyActivityRestraint
     let banMonthsOk :=
       decide (36 ≤ f.proposedOccupationalBanMonths ∧ f.proposedOccupationalBanMonths ≤ 60)
     let occBan :=
       f.sentencedToCriminalPenalty.and
         (f.needsPostCustodyReoffendingPrevention.and
           (FactStatus.ofBool (banMonthsOk && f.banStartAnchor.isSome)))
     { probationEligible := probEligible
       probationMandatory := probMandatory
       probationRestrainingOrderValid := probRestraint
       postCustodyOccupationalBanValid := occBan }⟩

/-- 《法释〔2022〕19号》第6至9条联读《刑法》第229条的安全评价中介组织人员三档刑事责任。 -/
@[legal_model, legal_non_action] inductive SafetyEvalIntermediaryTier where
  | intentionalBasicFiveYearsOrLessFine
  | intentionalMajorProjectFiveToTenYearsFine
  | negligentMajorInaccuracyThreeYearsOrLess
  deriving DecidableEq, Repr

@[legal_model] def safetyEvalIntermediaryTiers :
    LegalModel (List SafetyEvalIntermediaryTier) :=
  ⟨{ source := ⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
        "2022-12-19", 7, "1"⟩,
        "承担安全评价职责的中介组织的人员故意提供虚假证明文件，有下列情形之一的，属于刑法第二百二十九条第一款规定的“情节严重”：\n（一）造成死亡一人以上或者重伤三人以上安全事故的；\n（二）造成直接经济损失五十万元以上安全事故的；\n（三）违法所得数额十万元以上的；\n（四）两年内因故意提供虚假证明文件受过两次以上行政处罚，又故意提供虚假证明文件的；\n（五）其他情节严重的情形。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
          "2022-12-19", 7, "2"⟩,
          "在涉及公共安全的重大工程、项目中提供虚假的安全评价文件，有下列情形之一的，属于刑法第二百二十九条第一款第三项规定的“致使公共财产、国家和人民利益遭受特别重大损失”：\n（一）造成死亡三人以上或者重伤十人以上安全事故的；\n（二）造成直接经济损失五百万元以上安全事故的；\n（三）其他致使公共财产、国家和人民利益遭受特别重大损失的情形。"⟩,
        .relatedProvision, "第7条第2款涉公共安全重大工程项目特别重大损失升入第229条第1款第3项（五至十年有期徒刑并处罚金）。"⟩,
       ⟨⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
          "2022-12-19", 8, "1"⟩,
          "承担安全评价职责的中介组织的人员，严重不负责任，出具的证明文件有重大失实，有下列情形之一的，属于刑法第二百二十九条第三款规定的“造成严重后果”：\n（一）造成死亡一人以上或者重伤三人以上安全事故的；\n（二）造成直接经济损失一百万元以上安全事故的；\n（三）其他造成严重后果的情形。"⟩,
        .relatedProvision, "第8条严重不负责任出具证明文件重大失实造成严重后果适用第229条第3款（三年以下有期徒刑或拘役，并处或单处罚金）。"⟩]
     methods := [.literal, .systematic]
     conclusion := "安全评价中介犯罪分设故意提供虚假证明文件基本档（五年以下并处罚金）、涉公共安全重大工程项目特别重大损失加重档（五至十年并处罚金）及过失出具证明文件重大失实档（三年以下并处或单处罚金）。"
     scopeNote := "注意故意犯基本档直接经济损失门槛为50万元（50,000,000分），而过失重大失实档直接经济损失门槛为100万元（100,000,000分）。" },
   [.intentionalBasicFiveYearsOrLessFine,
    .intentionalMajorProjectFiveToTenYearsFine,
    .negligentMajorInaccuracyThreeYearsOrLess]⟩

@[legal_model] def safetyEvalIntermediaryTierTerms :
    LegalModel.EnumerationMapping safetyEvalIntermediaryTiers :=
  { entries := [
      ("情节严重", [.intentionalBasicFiveYearsOrLessFine]),
      ("特别重大损失", [.intentionalMajorProjectFiveToTenYearsFine]),
      ("造成严重后果", [.negligentMajorInaccuracyThreeYearsOrLess])] }

/-- 《法释〔2022〕19号》第6至9条安全评价中介人员故意提供虚假证明文件或严重不负责任重大失实及单位犯罪事实记录。 -/
@[legal_model] structure SafetyEvalIntermediaryFacts where
  providesFalseSafetyEvalDocument : FactStatus
  hasSubjectiveIntentOnFalsity : FactStatus
  inMajorPublicSafetyProject : FactStatus
  grosslyIrresponsibleMajorInaccuracy : FactStatus
  accidentDeaths : Nat
  accidentSeriousInjuries : Nat
  accidentDirectLossFen : Nat
  illegalGainFen : Nat
  priorAdminPenaltiesWithinTwoYears : Nat
  otherIntentionalSeriousPlot : FactStatus
  otherMajorProjectEspecialLoss : FactStatus
  otherNegligentSeriousConsequence : FactStatus
  committedByIntermediaryUnit : Bool

/-- 《法释〔2022〕19号》第6条（第1至3款）、第7条（第1至3款）、第8条、第9条安全评价中介刑事定档与单位双罚判定 `(责任人员定档, 是否对中介组织判处罚金双罚)`。 -/
@[legal_model] def evaluateFashi2022Arts6To9Intermediary :
    LegalModel (SafetyEvalIntermediaryFacts → Option SafetyEvalIntermediaryTier × Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
        "2022-12-19", 6, "2"⟩,
        "生产经营单位提供虚假材料、影响评价结论，承担安全评价职责的中介组织的人员对评价结论与实际情况不符无主观故意的，不属于刑法第二百二十九条第一款规定的“故意提供虚假证明文件”。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
          "2022-12-19", 6, "1"⟩,
          "承担安全评价职责的中介组织的人员提供的证明文件有下列情形之一的，属于刑法第二百二十九条第一款规定的“虚假证明文件”：\n（一）故意伪造的；\n（二）在周边环境、主要建（构）筑物、工艺、装置、设备设施等重要内容上弄虚作假，导致与评价期间实际情况不符，影响评价结论的；\n（三）隐瞒生产经营单位重大事故隐患及整改落实情况、主要灾害等级等情况，影响评价结论的；\n（四）伪造、篡改生产经营单位相关信息、数据、技术报告或者结论等内容，影响评价结论的；\n（五）故意采用存疑的第三方证明材料、监测检验报告，影响评价结论的；\n（六）有其他弄虚作假行为，影响评价结论的情形。"⟩,
        .relatedProvision, "第6条第1款六类虚假安全评价证明文件认定情形。"⟩,
       ⟨⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
          "2022-12-19", 6, "3"⟩,
          "有本条第二款情形，承担安全评价职责的中介组织的人员严重不负责任，导致出具的证明文件有重大失实，造成严重后果的，依照刑法第二百二十九条第三款的规定追究刑事责任。"⟩,
        .relatedProvision, "第6条第3款无故意但严重不负责任导致重大失实造成严重后果的转依第229条第3款追责。"⟩,
       ⟨safetyEvalIntermediaryTiers.reading.source, .relatedProvision,
        "第7条第1款故意犯基本档门槛（1死/3重伤/50万元损失/10万元违法所得/两年内2次以上行政处罚）。"⟩,
       ⟨⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
          "2022-12-19", 7, "2"⟩,
          "在涉及公共安全的重大工程、项目中提供虚假的安全评价文件，有下列情形之一的，属于刑法第二百二十九条第一款第三项规定的“致使公共财产、国家和人民利益遭受特别重大损失”：\n（一）造成死亡三人以上或者重伤十人以上安全事故的；\n（二）造成直接经济损失五百万元以上安全事故的；\n（三）其他致使公共财产、国家和人民利益遭受特别重大损失的情形。"⟩,
        .relatedProvision, "第7条第2款涉公共安全重大工程项目加重档门槛（3死/10重伤/500万元损失）。"⟩,
       ⟨⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
          "2022-12-19", 7, "3"⟩,
          "承担安全评价职责的中介组织的人员有刑法第二百二十九条第一款行为，在裁量刑罚时，应当考虑其行为手段、主观过错程度、对安全事故的发生所起作用大小及其获利情况、一贯表现等因素，综合评估社会危害性，依法裁量刑罚，确保罪责刑相适应。"⟩,
        .relatedProvision, "第7条第3款罪责刑相适应量刑考量原则。"⟩,
       ⟨⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
          "2022-12-19", 8, "1"⟩,
          "承担安全评价职责的中介组织的人员，严重不负责任，出具的证明文件有重大失实，有下列情形之一的，属于刑法第二百二十九条第三款规定的“造成严重后果”：\n（一）造成死亡一人以上或者重伤三人以上安全事故的；\n（二）造成直接经济损失一百万元以上安全事故的；\n（三）其他造成严重后果的情形。"⟩,
        .relatedProvision, "第8条过失重大失实门槛（1死/3重伤/100万元损失）。"⟩,
       ⟨⟨⟨.pending "fashi_2022_19" "最高人民法院、最高人民检察院关于办理危害生产安全刑事案件适用法律若干问题的解释（二）",
          "2022-12-19", 9, "1"⟩,
          "承担安全评价职责的中介组织犯刑法第二百二十九条规定之罪的，对该中介组织判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照本解释第七条、第八条的规定处罚。"⟩,
        .relatedProvision, "第9条单位犯罪双罚制：对中介组织判处罚金，并对主管人员和直接责任人员按自然人标准处罚。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 229 "1"
        "承担资产评估、验资、验证、会计、审计、法律服务、保荐、安全评价、环境影响评价、环境监测等职责的中介组织的人员故意提供虚假证明文件，情节严重的，处五年以下有期徒刑或者拘役，并处罚金；有下列情形之一的，处五年以上十年以下有期徒刑，并处罚金：",
        .relatedProvision, "《刑法》第229条第1款提供虚假证明文件罪法定刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 229 "3"
        "第一款规定的人员，严重不负责任，出具的证明文件有重大失实，造成严重后果的，处三年以下有期徒刑或者拘役，并处或者单处罚金。",
        .relatedProvision, "《刑法》第229条第3款出具证明文件重大失实罪法定刑。"⟩]
     methods := [.literal, .systematic]
     conclusion := "有主观故意提供虚假安全评价文件时，涉公共安全重大工程项目且达3死/10重伤/500万元损失的定五至十年档，否则达1死/3重伤/50万元事故损失/10万元违法所得/两年内2次以上行政处罚的定五年以下档；无主观故意不构成故意提供虚假证明文件罪，但严重不负责任致重大失实且达1死/3重伤/100万元事故损失的定三年以下档；单位犯罪同步对中介组织判处罚金。"
     scopeNote := "同时索取或非法收受他人财物构成犯罪的，另依《刑法》第229条第2款依照处罚较重的规定定罪处罚。" },
   fun f =>
     let intentionalAct := f.providesFalseSafetyEvalDocument.and f.hasSubjectiveIntentOnFalsity
     let majorProjAggravated :=
       intentionalAct.and
         (f.inMajorPublicSafetyProject.and
           ((FactStatus.ofBool
             (decide (3 ≤ f.accidentDeaths ∨ 10 ≤ f.accidentSeriousInjuries ∨
                      500_000_000 ≤ f.accidentDirectLossFen))).or
             f.otherMajorProjectEspecialLoss))
     let intentionalBasic :=
       intentionalAct.and
         ((FactStatus.ofBool
           (decide (1 ≤ f.accidentDeaths ∨ 3 ≤ f.accidentSeriousInjuries ∨
                    50_000_000 ≤ f.accidentDirectLossFen ∨
                    10_000_000 ≤ f.illegalGainFen ∨
                    2 ≤ f.priorAdminPenaltiesWithinTwoYears))).or
           f.otherIntentionalSeriousPlot)
     let negligentSerious :=
       f.grosslyIrresponsibleMajorInaccuracy.and
         ((FactStatus.ofBool
           (decide (1 ≤ f.accidentDeaths ∨ 3 ≤ f.accidentSeriousInjuries ∨
                    100_000_000 ≤ f.accidentDirectLossFen))).or
           f.otherNegligentSeriousConsequence)
     let tier? :=
       if majorProjAggravated == .established then
         some .intentionalMajorProjectFiveToTenYearsFine
       else if intentionalBasic == .established then
         some .intentionalBasicFiveYearsOrLessFine
       else if negligentSerious == .established then
         some .negligentMajorInaccuracyThreeYearsOrLess
       else none
     (tier?, tier?.isSome && f.committedByIntermediaryUnit)⟩

theorem probationBar_art134Para2_and_art137_aggravated_unconditional_and_art72_iff :
    (∀ f : ProductionProbationAndBanFacts,
      (evaluateProductionProbationAndOccupationalBan.expected f).probationEligible = .established ↔
        f.isPublicSurveillance = false ∧
        ((f.isCriminalDetention = true ∧ 1 ≤ f.pronouncedCustodyMonths ∧ f.pronouncedCustodyMonths ≤ 6) ∨
         (f.isCriminalDetention = false ∧ 6 ≤ f.pronouncedCustodyMonths ∧ f.pronouncedCustodyMonths ≤ 36)) ∧
        f.minorCrimeCircumstances = .established ∧
        f.repentanceShown = .established ∧
        f.noReoffendingRisk = .established ∧
        f.noMajorAdverseCommunityImpact = .established) ∧
    (∀ f : ProductionProbationAndBanFacts,
      (evaluateProductionProbationAndOccupationalBan.expected f).probationMandatory = .established ↔
        (evaluateProductionProbationAndOccupationalBan.expected f).probationEligible = .established ∧
        f.mandatoryCategory.isSome = true) ∧
    (∀ f : ProductionProbationAndBanFacts,
      (productionMonthsWithinTier.expected .fiveYearsOrMoreFixedTerm f.pronouncedCustodyMonths = true ∨
       productionMonthsWithinTier.expected .fiveToTenYearsFixedTerm f.pronouncedCustodyMonths = true ∨
       37 ≤ f.pronouncedCustodyMonths ∨
       f.isPublicSurveillance = true ∨
       f.minorCrimeCircumstances = .negated ∨
       f.noReoffendingRisk = .negated) →
      (evaluateProductionProbationAndOccupationalBan.expected f).probationEligible = .negated) ∧
    (evaluateProductionProbationAndOccupationalBan.expected
      ⟨true, false, 0, .established, .established, .established, .established,
       some .minorUnder18, .established, .established, .established, 36, some .paroleDate⟩).probationEligible = .negated ∧
    (evaluateProductionProbationAndOccupationalBan.expected
      ⟨true, false, 1, .established, .established, .established, .established,
       some .minorUnder18, .established, .established, .established, 36, some .paroleDate⟩).probationMandatory = .established ∧
    (evaluateProductionProbationAndOccupationalBan.expected
      ⟨true, false, 6, .established, .established, .established, .established,
       none, .established, .established, .established, 36, some .paroleDate⟩).probationEligible = .established ∧
    (evaluateProductionProbationAndOccupationalBan.expected
      ⟨true, false, 7, .established, .established, .established, .established,
       none, .established, .established, .established, 36, some .paroleDate⟩).probationEligible = .negated ∧
    (evaluateProductionProbationAndOccupationalBan.expected
      ⟨false, false, 5, .established, .established, .established, .established,
       none, .established, .established, .established, 36, some .paroleDate⟩).probationEligible = .negated ∧
    (evaluateProductionProbationAndOccupationalBan.expected
      ⟨false, false, 6, .established, .established, .established, .established,
       none, .established, .established, .established, 36, some .paroleDate⟩).probationEligible = .established ∧
    (evaluateProductionProbationAndOccupationalBan.expected
      ⟨false, false, 36, .established, .established, .established, .established,
       none, .established, .established, .established, 36, some .paroleDate⟩).probationEligible = .established ∧
    (evaluateProductionProbationAndOccupationalBan.expected
      ⟨false, false, 37, .established, .established, .established, .established,
       some .pregnantWoman, .established, .established, .established, 36, some .paroleDate⟩).probationEligible = .negated := by
  refine ⟨?_, ?_, ?_, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩
  · intro f
    dsimp only [evaluateProductionProbationAndOccupationalBan]
    simp only [FactStatus.and_eq_established_iff]
    cases hSurv : f.isPublicSurveillance <;> cases hDet : f.isCriminalDetention
    · by_cases hM : 6 ≤ f.pronouncedCustodyMonths ∧ f.pronouncedCustodyMonths ≤ 36 <;>
        simp [FactStatus.ofBool, hM]
    · by_cases hM : 1 ≤ f.pronouncedCustodyMonths ∧ f.pronouncedCustodyMonths ≤ 6 <;>
        simp [FactStatus.ofBool, hM]
    · simp [FactStatus.ofBool]
    · simp [FactStatus.ofBool]
  · intro f
    dsimp only [evaluateProductionProbationAndOccupationalBan]
    rw [FactStatus.and_eq_established_iff]
    cases f.mandatoryCategory.isSome <;> simp [FactStatus.ofBool]
  · intro f hBar
    dsimp only [evaluateProductionProbationAndOccupationalBan]
    rcases hBar with h134_2 | h137 | hGt36 | hSurv | hNoMinor | hRisk
    · have hGe60 : 60 ≤ f.pronouncedCustodyMonths := by
        have := (productionMonthsWithinTier_iff .fiveYearsOrMoreFixedTerm f.pronouncedCustodyMonths).mp h134_2
        exact this.1
      have hTermFalse :
          (!f.isPublicSurveillance &&
            (if f.isCriminalDetention then
               decide (1 ≤ f.pronouncedCustodyMonths ∧ f.pronouncedCustodyMonths ≤ 6)
             else
               decide (6 ≤ f.pronouncedCustodyMonths ∧ f.pronouncedCustodyMonths ≤ 36))) = false := by
        cases f.isPublicSurveillance <;> cases f.isCriminalDetention <;> simp <;> omega
      rw [hTermFalse]
      rfl
    · have hGe60 : 60 ≤ f.pronouncedCustodyMonths := by
        have := (productionMonthsWithinTier_iff .fiveToTenYearsFixedTerm f.pronouncedCustodyMonths).mp h137
        exact this.1
      have hTermFalse :
          (!f.isPublicSurveillance &&
            (if f.isCriminalDetention then
               decide (1 ≤ f.pronouncedCustodyMonths ∧ f.pronouncedCustodyMonths ≤ 6)
             else
               decide (6 ≤ f.pronouncedCustodyMonths ∧ f.pronouncedCustodyMonths ≤ 36))) = false := by
        cases f.isPublicSurveillance <;> cases f.isCriminalDetention <;> simp <;> omega
      rw [hTermFalse]
      rfl
    · have hTermFalse :
          (!f.isPublicSurveillance &&
            (if f.isCriminalDetention then
               decide (1 ≤ f.pronouncedCustodyMonths ∧ f.pronouncedCustodyMonths ≤ 6)
             else
               decide (6 ≤ f.pronouncedCustodyMonths ∧ f.pronouncedCustodyMonths ≤ 36))) = false := by
        cases f.isPublicSurveillance <;> cases f.isCriminalDetention <;> simp <;> omega
      rw [hTermFalse]
      rfl
    · rw [hSurv]
      rfl
    · simp only [and_negated_iff]
      right; left; exact hNoMinor
    · simp only [and_negated_iff]
      right; right; right; left; exact hRisk

theorem fashi2015Art16_probationRestrainingOrder_vs_art37_1_occupationalBan_36To60Months_iff :
    (∀ f : ProductionProbationAndBanFacts,
      (evaluateProductionProbationAndOccupationalBan.expected f).probationRestrainingOrderValid = .established ↔
        (evaluateProductionProbationAndOccupationalBan.expected f).probationEligible = .established ∧
        f.needsProbationSafetyActivityRestraint = .established) ∧
    (∀ f : ProductionProbationAndBanFacts,
      (evaluateProductionProbationAndOccupationalBan.expected f).postCustodyOccupationalBanValid = .established ↔
        f.sentencedToCriminalPenalty = .established ∧
        f.needsPostCustodyReoffendingPrevention = .established ∧
        36 ≤ f.proposedOccupationalBanMonths ∧
        f.proposedOccupationalBanMonths ≤ 60 ∧
        f.banStartAnchor.isSome = true) ∧
    (evaluateProductionProbationAndOccupationalBan.expected
      ⟨false, false, 60, .negated, .established, .established, .established,
       none, .established, .established, .established, 35, some .sentenceExecutionCompletedDate⟩).postCustodyOccupationalBanValid = .negated ∧
    (evaluateProductionProbationAndOccupationalBan.expected
      ⟨false, false, 60, .negated, .established, .established, .established,
       none, .established, .established, .established, 36, some .sentenceExecutionCompletedDate⟩).postCustodyOccupationalBanValid = .established ∧
    (evaluateProductionProbationAndOccupationalBan.expected
      ⟨false, false, 60, .negated, .established, .established, .established,
       none, .established, .established, .established, 60, some .paroleDate⟩).postCustodyOccupationalBanValid = .established ∧
    (evaluateProductionProbationAndOccupationalBan.expected
      ⟨false, false, 60, .negated, .established, .established, .established,
       none, .established, .established, .established, 61, some .paroleDate⟩).postCustodyOccupationalBanValid = .negated ∧
    (evaluateProductionProbationAndOccupationalBan.expected
      ⟨false, false, 60, .negated, .established, .established, .established,
       none, .established, .established, .established, 48, none⟩).postCustodyOccupationalBanValid = .negated := by
  refine ⟨?_, ?_, by decide, by decide, by decide, by decide, by decide⟩
  · intro f
    dsimp only [evaluateProductionProbationAndOccupationalBan]
    exact FactStatus.and_eq_established_iff _ _
  · intro f
    dsimp only [evaluateProductionProbationAndOccupationalBan]
    simp only [FactStatus.and_eq_established_iff]
    cases f.banStartAnchor.isSome
    · simp [FactStatus.ofBool]
    · by_cases hM : 36 ≤ f.proposedOccupationalBanMonths ∧ f.proposedOccupationalBanMonths ≤ 60 <;>
        simp [FactStatus.ofBool, hM]

theorem fashi2022Arts6To9_safetyEvalIntermediary_500k_vs_1m_loss_asymmetry_iff :
    let baseEval : SafetyEvalIntermediaryFacts :=
      { providesFalseSafetyEvalDocument := .established
        hasSubjectiveIntentOnFalsity := .established
        inMajorPublicSafetyProject := .negated
        grosslyIrresponsibleMajorInaccuracy := .negated
        accidentDeaths := 0
        accidentSeriousInjuries := 0
        accidentDirectLossFen := 0
        illegalGainFen := 0
        priorAdminPenaltiesWithinTwoYears := 0
        otherIntentionalSeriousPlot := .negated
        otherMajorProjectEspecialLoss := .negated
        otherNegligentSeriousConsequence := .negated
        committedByIntermediaryUnit := false }
    evaluateFashi2022Arts6To9Intermediary.expected
      { baseEval with accidentDirectLossFen := 49_999_999, illegalGainFen := 9_999_999,
                      priorAdminPenaltiesWithinTwoYears := 1, accidentSeriousInjuries := 2 } =
      (none, false) ∧
    evaluateFashi2022Arts6To9Intermediary.expected
      { baseEval with accidentDirectLossFen := 50_000_000, committedByIntermediaryUnit := true } =
      (some .intentionalBasicFiveYearsOrLessFine, true) ∧
    evaluateFashi2022Arts6To9Intermediary.expected
      { baseEval with accidentDeaths := 1 } =
      (some .intentionalBasicFiveYearsOrLessFine, false) ∧
    evaluateFashi2022Arts6To9Intermediary.expected
      { baseEval with accidentSeriousInjuries := 3 } =
      (some .intentionalBasicFiveYearsOrLessFine, false) ∧
    evaluateFashi2022Arts6To9Intermediary.expected
      { baseEval with illegalGainFen := 10_000_000 } =
      (some .intentionalBasicFiveYearsOrLessFine, false) ∧
    evaluateFashi2022Arts6To9Intermediary.expected
      { baseEval with priorAdminPenaltiesWithinTwoYears := 2 } =
      (some .intentionalBasicFiveYearsOrLessFine, false) ∧
    evaluateFashi2022Arts6To9Intermediary.expected
      { baseEval with hasSubjectiveIntentOnFalsity := .negated,
                      grosslyIrresponsibleMajorInaccuracy := .established,
                      accidentDirectLossFen := 99_999_999, accidentSeriousInjuries := 2 } =
      (none, false) ∧
    evaluateFashi2022Arts6To9Intermediary.expected
      { baseEval with hasSubjectiveIntentOnFalsity := .negated,
                      grosslyIrresponsibleMajorInaccuracy := .established,
                      accidentDirectLossFen := 100_000_000, committedByIntermediaryUnit := true } =
      (some .negligentMajorInaccuracyThreeYearsOrLess, true) ∧
    evaluateFashi2022Arts6To9Intermediary.expected
      { baseEval with hasSubjectiveIntentOnFalsity := .negated,
                      grosslyIrresponsibleMajorInaccuracy := .established,
                      accidentDeaths := 1 } =
      (some .negligentMajorInaccuracyThreeYearsOrLess, false) ∧
    evaluateFashi2022Arts6To9Intermediary.expected
      { baseEval with hasSubjectiveIntentOnFalsity := .negated,
                      grosslyIrresponsibleMajorInaccuracy := .established,
                      accidentSeriousInjuries := 3 } =
      (some .negligentMajorInaccuracyThreeYearsOrLess, false) ∧
    evaluateFashi2022Arts6To9Intermediary.expected
      { baseEval with inMajorPublicSafetyProject := .established,
                      accidentDeaths := 2, accidentSeriousInjuries := 9,
                      accidentDirectLossFen := 499_999_999 } =
      (some .intentionalBasicFiveYearsOrLessFine, false) ∧
    evaluateFashi2022Arts6To9Intermediary.expected
      { baseEval with inMajorPublicSafetyProject := .established,
                      accidentDeaths := 3 } =
      (some .intentionalMajorProjectFiveToTenYearsFine, false) ∧
    evaluateFashi2022Arts6To9Intermediary.expected
      { baseEval with inMajorPublicSafetyProject := .established,
                      accidentSeriousInjuries := 10 } =
      (some .intentionalMajorProjectFiveToTenYearsFine, false) ∧
    evaluateFashi2022Arts6To9Intermediary.expected
      { baseEval with inMajorPublicSafetyProject := .established,
                      accidentDirectLossFen := 500_000_000, committedByIntermediaryUnit := true } =
      (some .intentionalMajorProjectFiveToTenYearsFine, true) ∧
    (∀ f : SafetyEvalIntermediaryFacts,
      (evaluateFashi2022Arts6To9Intermediary.expected f).2 = true ↔
        (evaluateFashi2022Arts6To9Intermediary.expected f).1.isSome = true ∧
        f.committedByIntermediaryUnit = true) := by
  refine ⟨by decide, by decide, by decide, by decide, by decide, by decide, by decide,
          by decide, by decide, by decide, by decide, by decide, by decide, by decide, ?_⟩
  intro f
  dsimp only [evaluateFashi2022Arts6To9Intermediary]
  simp [Bool.and_eq_true]

example :
    let positions := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (r.source :: r.supporting.map (·.source)).map fun t =>
        (t.provision.article, t.provision.paragraph)
    [productionCustodialTiers.reading,
     productionFineModes.reading,
     productionSafetyOffences.reading,
     productionCustodialMonthBounds.reading,
     productionMonthsWithinTier.reading,
     offenceFineRegime.reading,
     productionSubjectRoles.reading,
     engineeringUnitKinds.reading,
     isSupervisoryOrControllerRole.reading,
     subjectEligibleForOffence.reading,
     art134Para2ConductModalities.reading,
     qualifiesForcedRiskyOperation.reading,
     qualifiesRecklessOrganizedOperation.reading,
     qualifiesArt134Para2ConductAndSubject.reading,
     classifyArt134Para2Modalities.reading,
     accidentSeverityTiers.reading,
     qualifiesStandardBasicConsequence.reading,
     qualifiesStandardAggravatedConsequence.reading,
     qualifiesArt138BasicConsequence.reading,
     qualifiesArt138AggravatedConsequence.reading,
     evaluateStandardAccidentTier.reading,
     routeAccidentSentenceBand.reading,
     qualifiesSpecializedAccidentConviction.reading,
     art139_1SeverityTiers.reading,
     qualifiesArt139_1SubjectOrColluder.reading,
     qualifiesArt139_1Serious.reading,
     qualifiesArt139_1EspeciallySerious.reading,
     routeArt139_1SentenceBand.reading,
     evaluatePostAccidentEscalationAndConcurrence.reading,
     postAccidentOrSupervisoryRedirectCharges.reading,
     routeFashi2015Art10Conversion.reading,
     evaluateFashi2015Art11And15Charges.reading,
     evaluateFashi2015Arts12To14Sentencing.reading,
     dangerousOperationProngs.reading,
     orderRefusalManners.reading,
     highRiskOperationSectors.reading,
     hazardEliminationDispositions.reading,
     qualifiesArt134_1Prong1.reading,
     classifyOrderRefusalManners.reading,
     qualifiesArt134_1Prong2AndBriberyConcurrence.reading,
     qualifiesArt134_1Prong3.reading,
     classifyTriggeredDangerousProngs.reading,
     qualifiesArt134_1DangerousOperations.reading,
     routeArt134_1OrActualCasualtyShift.reading,
     evaluateFashi2022Arts10And11Leniency.reading,
     probationMandatoryCategories.reading,
     occupationalBanStartAnchors.reading,
     evaluateProductionProbationAndOccupationalBan.reading,
     safetyEvalIntermediaryTiers.reading,
     evaluateFashi2022Arts6To9Intermediary.reading].map positions =
    [[(134, "1"), (134, "2"), ((.inserted 134 1), "1"), (137, "1")],
     [(137, "1"), (134, "1")],
     [(134, "1"), (134, "2"), ((.inserted 134 1), "1"), (135, "1"), ((.inserted 135 1), "1"), (136, "1"), (137, "1"), (138, "1"), (139, "1"), ((.inserted 139 1), "1")],
     [(99, "1"), (45, "1"), (134, "1"), (134, "2"), ((.inserted 134 1), "1"), (137, "1")],
     [(45, "1"), (99, "1"), (134, "1")],
     [(137, "1"), (134, "2"), ((.inserted 134 1), "1"), (135, "1"), ((.inserted 135 1), "1"), (136, "1"), (137, "1"), (138, "1"), (139, "1"), ((.inserted 139 1), "1")],
     [(1, "1"), (2, "1"), (3, "1"), (4, "1")],
     [(137, "1")],
     [(2, "1"), (1, "1")],
     [(2, "1"), (1, "1"), (2, "1"), (3, "1"), (4, "1")],
     [(1, "1"), (1, "2")],
     [(1, "1"), (5, "1"), (12, "1")],
     [(1, "2"), (4, "1"), (4, "3")],
     [(134, "2"), (2, "1"), (1, "1"), (1, "2")],
     [(4, "1"), (1, "1"), (1, "2")],
     [(6, "1"), (7, "1")],
     [(6, "1"), (6, "2"), (6, "3")],
     [(7, "1"), (7, "2"), (7, "3")],
     [(6, "4"), (138, "1"), (6, "1")],
     [(7, "4"), (6, "4")],
     [(6, "2"), (6, "1"), (7, "1")],
     [(7, "2"), (6, "1"), (7, "1"), (6, "2"), (7, "3"), (6, "4")],
     [(139, "1"), (135, "1"), ((.inserted 135 1), "1"), (136, "1"), (137, "1"), (138, "1")],
     [(8, "1"), (8, "2")],
     [(9, "1"), (4, "1")],
     [(8, "1"), ((.inserted 139 1), "1"), (9, "1")],
     [(8, "2"), ((.inserted 139 1), "1"), (8, "1")],
     [((.inserted 139 1), "1"), (8, "1"), (8, "2")],
     [(7, "3"), (7, "1"), (8, "1"), ((.inserted 139 1), "1")],
     [(10, "1"), (11, "1"), (15, "1")],
     [(10, "1"), (232, "1"), (234, "2")],
     [(15, "1"), (15, "2"), (11, "1"), (397, "1"), (402, "1")],
     [(12, "1"), (12, "2"), (13, "1"), (14, "1"), (17, "1")],
     [((.inserted 134 1), "1"), ((.inserted 134 1), "1.1"), ((.inserted 134 1), "1.2"), ((.inserted 134 1), "1.3")],
     [(3, "1")],
     [((.inserted 134 1), "1.3")],
     [(10, "1")],
     [((.inserted 134 1), "1.1")],
     [(3, "3"), (3, "1")],
     [((.inserted 134 1), "1.2"), (3, "1"), (3, "2"), (3, "3")],
     [((.inserted 134 1), "1.3"), (4, "2")],
     [(4, "2"), ((.inserted 134 1), "1.1"), ((.inserted 134 1), "1.2"), ((.inserted 134 1), "1.3")],
     [((.inserted 134 1), "1"), ((.inserted 134 1), "1.1"), ((.inserted 134 1), "1.2"), ((.inserted 134 1), "1.3"), (2, "1")],
     [(5, "1"), ((.inserted 134 1), "1"), (6, "1"), (7, "2")],
     [(11, "1"), (10, "1")],
     [(72, "1")],
     [(16, "1")],
     [(16, "1"), (72, "1"), (72, "1.1"), (72, "1.2"), (72, "1.3"), (72, "1.4"), (72, "2"), ((.inserted 37 1), "1")],
     [(7, "1"), (7, "2"), (8, "1")],
     [(6, "2"), (6, "1"), (6, "3"), (7, "1"), (7, "2"), (7, "3"), (8, "1"), (9, "1"), (229, "1"), (229, "3")]] := rfl

/-- 两高一部危险作业罪首批典型案例（物流仓库拒不执行重大事故隐患停产整顿指令案）校准验证：
零伤亡现实危险入罪（0–12个月）、无行政责令严格阻断第2项入罪、以及发生1人死亡实害事故时向第134条重大责任事故罪跃迁。 -/
private theorem typicalCase_dangerousOperations_stopOrder_calibration :
    let zeroHarm : AccidentConsequenceFacts :=
      { deaths := 0, seriousInjuries := 0, directLossFen := 0,
        bearsPrimaryResponsibility := .established,
        otherSeriousConsequence := .negated,
        otherEspeciallyEgregious := .negated,
        adverseSocialImpact := .negated }
    let stopOrderCase : DangerousOperationsFacts :=
      { role := .actualController,
        violatesSafetyManagementRules := .established,
        hasRealisticImminentDanger := .established,
        closesOrDestroysSafetyMonitoringAlarmLifesaving := .negated,
        tampersConcealsOrDestroysSafetyData := .negated,
        majorAccidentHazardExists := .established,
        regulatoryStopOrRectificationOrderIssued := .established,
        orderHasLegalBasisClearReasonableTerms := .established,
        actorCapableOfExecutingOrder := .established,
        refusalUnjustifiedIntentional := .established,
        refusalFabricatesHazardEliminated := .established,
        refusalByBriberyOrImproperMeans := .negated,
        briberyConstitutesArt389Or393 := .negated,
        lacksSafetyApprovalOrLicense := .negated,
        highRiskSector := none,
        otherHighlyDangerousProductionActivity := .negated,
        actualConsequences := zeroHarm,
        targetHeavierCasualtyOffence := .majorLiabilityAccident134Para1 }
    qualifiesArt134_1DangerousOperations.expected stopOrderCase = .established ∧
    routeArt134_1OrActualCasualtyShift.expected stopOrderCase =
      some ⟨.dangerousOperations134_1, .upToOneYearDetentionOrSurveillance, .noFine⟩ ∧
    qualifiesArt134_1DangerousOperations.expected
      { stopOrderCase with regulatoryStopOrRectificationOrderIssued := .negated } = .negated ∧
    routeArt134_1OrActualCasualtyShift.expected
      { stopOrderCase with actualConsequences := { zeroHarm with deaths := 1 } } =
      some ⟨.majorLiabilityAccident134Para1, .upToThreeYearsOrDetention, .noFine⟩ := by
  decide

end CnLaw.Semantics.Criminal.GeneralProvisions.ProductionSafetyAndDangerousOperations
