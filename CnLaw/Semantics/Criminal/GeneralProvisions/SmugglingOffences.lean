import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.LegalModel.Builders
import CnLaw.Kernel.Organization
import Init.Omega

/-!
# 《中华人民共和国刑法》分则第三章第二节走私罪与《法释〔2014〕10号》全条文纯内核形式化

版本与覆盖范围：
1. **《中华人民共和国刑法》**（`cn_08_001`，版别 `"2024-03-01"`）：
   - 总则**第52条**（罚金数额根据犯罪情节决定之总则基准）、**第99条**（“以上、以下、以内，包括本数”闭区间规则）；
   - 分则第三章第二节走私罪全节：**第151条第1至4款**（走私武器、弹药、核材料、假币罪，走私文物、贵重金属、珍贵动物及其制品罪，
     走私国家禁止进出口的货物、物品罪及单位双罚）、**第152条第1至3款**（走私淫秽物品罪、走私废物罪及单位双罚）、
     **第153条第1至3款**（走私普通货物、物品罪自然人三档倍比罚金与一年内二次走私行政处罚后又走私入罪、单位犯罪双罚与主刑封顶非对称、
     多次走私未经处理累计计税）、**第154条**（保税货物与特定减免税货物擅自境内销售牟利后续走私）、
     **第155条**（直接向走私人非法收购与内海领海界河界湖准走私）、**第156条**（通谋提供贷款资金账号发票证明或运输保管邮寄共犯）、
     **第157条第1款与第2款**（武装掩护走私依第151条第1款单罪升格从重 vs 暴力威胁抗拒缉私与第277条数罪并罚之严格二元对偶）；
   - 跨章转致关联条款：**第277条第1款与第5款**（妨害公务罪与袭警罪）、**第347条第1款**（走私毒品罪）、**第350条第1款**（走私制毒物品罪）。
2. **《最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释》**
   （`.pending "fashi_2014_10"`，`法释〔2014〕10号`，版别 `"2014-09-10"`，**第1条至第25条全量覆盖**）：
   - **第1至7条**：武器弹药三级量刑阶梯、枪支散件 `30 : 1` 折算、可用弹头弹壳五倍数量标准及报废弹头弹壳向第153条/第152条第2款分流、
     仿真枪与管制刀具依是否鉴定为枪支向第151条第3款/第1款分流、假币十倍几何阶梯（`2千/2万/20万元` 或 `200/2000/20000` 张枚）与流入市场升档；
   - **第8至12条**：禁止出口文物 `1 : 3 : 9` 级别折算与古脊椎动物/古人类化石转致、珍贵动物制品 `20万/100万元` 阶梯与不满 `10万元`
     留作纪念进境从宽出罪、第151条第3款六类禁止进出口货物物品五倍升档阶梯；
   - **第13至15条**：淫秽物品牟利/传播目的门槛与五倍升档、境外固液气态废物三类吨位标准（`1/5`、`5/25`、`20/100` 吨）与严重污染跨档跃升；
   - **第16至18条、第24条**：走私普通货物物品自然人 `10万/50万/250万元`（具五类严重情节时 `30万/150万元`）vs 单位 `20万/100万/500万元`
     的 `1 : 2` 税额门槛非对称、单位责任人最高档封顶“十年以上有期徒刑”（`120..180` 个月，无无期徒刑且无个人财产刑）与自然人无期徒刑+倍比罚金/没收财产
     的三重结构非对称、第17条一年内二次行政处罚后又走私普通货物的零税额入罪及零税额下 `[1×, 5×]` 倍比罚金坍缩为 `[0, 0]` 的反隐藏张力暴露、
     第18条未经行政与刑事处理批次累计计税；
   - **第19至23条、第25条**：保税货物外延、间接走私按标的五路分流与内海含入海口水域、无证/借证走私限制进出口货物择一重 vs 超许可数量专归第153条、
     藏匿违禁品实走私定罪与数罪并罚、三类走私犯罪既遂时点及旧解释废止衔接。

模型边界：所有金额与税额统一以整数“分”（`1 元 = 100 分`）精确运算，自由刑幅度统一以整月（`1 年 = 12 个月`）表示；待查明案件事实统一以
三值 `FactStatus`（`.established` / `.negated` / `.undetermined`）忠实传递，绝不作静默布尔坍缩或越权填补。
-/

namespace CnLaw.Semantics.Criminal.GeneralProvisions.SmugglingOffences
open CnLaw CnLaw.Organization

/-! ## 零、三值逻辑基础辅助引理 -/

@[legal_auxiliary "三值逻辑合取确证充要引理"]
private theorem and_established_iff (a b : FactStatus) :
    a.and b = .established ↔ a = .established ∧ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值逻辑析取确证充要引理"]
private theorem or_established_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值逻辑合取否定充要引理"]
private theorem and_negated_iff (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值逻辑析取否定充要引理"]
private theorem or_negated_iff (a b : FactStatus) :
    a.or b = .negated ↔ a = .negated ∧ b = .negated := by
  cases a <;> cases b <;> decide

/-! ## 一、走私罪与抗拒缉私关联条款的自由刑幅度、财产刑模式及第99条闭区间规则 -/

/-- 走私罪全节（第151至157条）及关联妨害公务/袭警罪（第277条）涉及的十三档法定主刑幅度。 -/
@[legal_model, legal_non_action] inductive SmugglingCustodialTier where
  | upToThreeYearsSurveillanceOrFine
  | upToThreeYearsDetentionOrSurveillance
  | upToThreeYearsOrDetention
  | upToFiveYearsFixedTerm
  | upToFiveYearsOrDetention
  | threeToSevenYearsFixedTerm
  | threeToTenYearsFixedTerm
  | fiveToTenYearsFixedTerm
  | fiveToFifteenYearsFixedTerm
  | sevenToFifteenYearsFixedTerm
  | tenToFifteenYearsFixedTerm
  | tenYearsOrMoreOrLife
  | lifeImprisonmentOnly
  deriving DecidableEq, Repr

@[legal_model] def smugglingCustodialTiers :
    LegalModel (List SmugglingCustodialTier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 151 "1"
        "走私武器、弹药、核材料或者伪造的货币的，处七年以上有期徒刑，并处罚金或者没收财产；情节特别严重的，处无期徒刑，并处没收财产；情节较轻的，处三年以上七年以下有期徒刑，并处罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 151 "2"
          "走私国家禁止出口的文物、黄金、白银和其他贵重金属或者国家禁止进出口的珍贵动物及其制品的，处五年以上十年以下有期徒刑，并处罚金；情节特别严重的，处十年以上有期徒刑或者无期徒刑，并处没收财产；情节较轻的，处五年以下有期徒刑，并处罚金。",
        .relatedProvision, "第151条第2款配置五年以下、五年以上十年以下及十年以上或者无期徒刑三档。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 151 "3"
          "走私珍稀植物及其制品等国家禁止进出口的其他货物、物品的，处五年以下有期徒刑或者拘役，并处或者单处罚金；情节严重的，处五年以上有期徒刑，并处罚金。",
        .relatedProvision, "第151条第3款配置五年以下或者拘役及五年以上有期徒刑两档。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 152 "1"
          "以牟利或者传播为目的，走私淫秽的影片、录像带、录音带、图片、书刊或者其他淫秽物品的，处三年以上十年以下有期徒刑，并处罚金；情节严重的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产；情节较轻的，处三年以下有期徒刑、拘役或者管制，并处罚金。",
        .relatedProvision, "第152条第1款配置三年以下有期徒刑拘役或者管制与三年以上十年以下有期徒刑等档位。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "2"
          "单位犯前款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，处三年以下有期徒刑或者拘役；情节严重的，处三年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑。",
        .relatedProvision, "第153条第2款对单位直接责任人员配置三年以下或者拘役、三年以上十年以下及纯定期刑十年以上有期徒刑三档。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 277 "1"
          "以暴力、威胁方法阻碍国家机关工作人员依法执行职务的，处三年以下有期徒刑、拘役、管制或者罚金。",
        .relatedProvision, "第157条第2款抗拒缉私并罚之第277条第1款配置三年以下有期徒刑、拘役、管制或者罚金。"⟩]
     methods := [.literal, .systematic]
     conclusion := "走私罪全节及抗拒缉私并罚条款共区分十三档主刑结构，其中第151条第1款特别严重档仅处无期徒刑，第153条第2款单位特别严重档仅处十年以上定期徒刑。"
     scopeNote := "有期徒刑单罪上限依总则第45条为十五年（180个月）。" },
   [.upToThreeYearsSurveillanceOrFine,
    .upToThreeYearsDetentionOrSurveillance,
    .upToThreeYearsOrDetention,
    .upToFiveYearsFixedTerm,
    .upToFiveYearsOrDetention,
    .threeToSevenYearsFixedTerm,
    .threeToTenYearsFixedTerm,
    .fiveToTenYearsFixedTerm,
    .fiveToFifteenYearsFixedTerm,
    .sevenToFifteenYearsFixedTerm,
    .tenToFifteenYearsFixedTerm,
    .tenYearsOrMoreOrLife,
    .lifeImprisonmentOnly]⟩

@[legal_model] def smugglingCustodialTierTerms :
    LegalModel.EnumerationMapping smugglingCustodialTiers :=
  smugglingCustodialTiers.mapAtoms [
    ("管制或者罚金", .upToThreeYearsSurveillanceOrFine),
    ("拘役或者管制", .upToThreeYearsDetentionOrSurveillance),
    ("三年以下有期徒刑或者拘役", .upToThreeYearsOrDetention),
    ("处五年以下有期徒刑，", .upToFiveYearsFixedTerm),
    ("五年以下有期徒刑或者拘役", .upToFiveYearsOrDetention),
    ("三年以上七年以下有期徒刑", .threeToSevenYearsFixedTerm),
    ("三年以上十年以下有期徒刑", .threeToTenYearsFixedTerm),
    ("五年以上十年以下有期徒刑", .fiveToTenYearsFixedTerm),
    ("处五年以上有期徒刑", .fiveToFifteenYearsFixedTerm),
    ("处七年以上有期徒刑", .sevenToFifteenYearsFixedTerm),
    ("处十年以上有期徒刑。", .tenToFifteenYearsFixedTerm),
    ("十年以上有期徒刑或者无期徒刑", .tenYearsOrMoreOrLife),
    ("处无期徒刑，", .lifeImprisonmentOnly)]

/-- 走私罪各档对行为人（自然人或单位直接责任人员）配置的七类附加财产刑模式。 -/
@[legal_model, legal_non_action] inductive SmugglingPropertyPenalty where
  | noPersonalPropertyPenalty
  | concurrentFine
  | concurrentOrStandaloneFine
  | concurrentFineOrConfiscation
  | mandatoryConfiscation
  | taxMultipleFineOneToFive
  | taxMultipleFineOneToFiveOrConfiscation
  deriving DecidableEq, Repr

@[legal_model] def smugglingPropertyPenalties :
    LegalModel (List SmugglingPropertyPenalty) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "1.3"
        "（三）走私货物、物品偷逃应缴税额特别巨大或者有其他特别严重情节的，处十年以上有期徒刑或者无期徒刑，并处偷逃应缴税额一倍以上五倍以下罚金或者没收财产。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 151 "1"
          "走私武器、弹药、核材料或者伪造的货币的，处七年以上有期徒刑，并处罚金或者没收财产；情节特别严重的，处无期徒刑，并处没收财产；情节较轻的，处三年以上七年以下有期徒刑，并处罚金。",
        .relatedProvision, "第151条第1款涵盖并处罚金、并处罚金或者没收财产、并处没收财产三类财产刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 151 "3"
          "走私珍稀植物及其制品等国家禁止进出口的其他货物、物品的，处五年以下有期徒刑或者拘役，并处或者单处罚金；情节严重的，处五年以上有期徒刑，并处罚金。",
        .relatedProvision, "第151条第3款第一档与第152条第2款第一档配置并处或者单处罚金。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "1.1"
          "（一）走私货物、物品偷逃应缴税额较大或者一年内曾因走私被给予二次行政处罚后又走私的，处三年以下有期徒刑或者拘役，并处偷逃应缴税额一倍以上五倍以下罚金。",
        .relatedProvision, "第153条第1款前两项配置偷逃应缴税额一倍以上五倍以下倍比罚金。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "2"
          "单位犯前款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，处三年以下有期徒刑或者拘役；情节严重的，处三年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑。",
        .relatedProvision, "第153条第2款仅对单位判处罚金，对直接负责的主管人员和其他直接责任人员不判处个人罚金或没收财产。"⟩]
     methods := [.literal, .systematic]
     conclusion := "走私罪个人财产刑严格区分无个人财产刑、并处罚金、并处或者单处罚金、并处罚金或者没收财产、并处没收财产、一至五倍税额罚金及一至五倍税额罚金或者没收财产七种法定模式。"
     scopeNote := "单位犯罪中针对单位法人判处的单位罚金由量刑结果中的 `unitFineRequired` 字段单独标记。" },
   [.noPersonalPropertyPenalty,
    .concurrentFine,
    .concurrentOrStandaloneFine,
    .concurrentFineOrConfiscation,
    .mandatoryConfiscation,
    .taxMultipleFineOneToFive,
    .taxMultipleFineOneToFiveOrConfiscation]⟩

@[legal_model] def smugglingPropertyPenaltyTerms :
    LegalModel.EnumerationMapping smugglingPropertyPenalties :=
  smugglingPropertyPenalties.mapAtoms [
    ("对单位判处罚金", .noPersonalPropertyPenalty),
    ("并处罚金。", .concurrentFine),
    ("并处或者单处罚金", .concurrentOrStandaloneFine),
    ("并处罚金或者没收财产", .concurrentFineOrConfiscation),
    ("并处没收财产", .mandatoryConfiscation),
    ("五倍以下罚金。", .taxMultipleFineOneToFive),
    ("罚金或者没收财产。", .taxMultipleFineOneToFiveOrConfiscation)]

/-- 走私罪犯罪主体类型：自然人 vs 单位（第151条第4款、第152条第3款、第153条第2款）。 -/
@[legal_model, legal_non_action] inductive SmugglingActorKind where
  | naturalPerson
  | unitActor
  deriving DecidableEq, Repr

@[legal_model] def smugglingActorKinds :
    LegalModel (List SmugglingActorKind) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "2"
        "单位犯前款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，处三年以下有期徒刑或者拘役；情节严重的，处三年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "1"
          "走私本法第一百五十一条、第一百五十二条、第三百四十七条规定以外的货物、物品的，根据情节轻重，分别依照下列规定处罚：",
        .relatedProvision, "第153条第1款及第151条第1至3款、第152条第1至2款直接规制自然人主体。"⟩]
     methods := [.literal, .systematic]
     conclusion := "走私犯罪区分自然人主体与单位主体；第151条、第152条单位与自然人同标双罚，而第153条单位与自然人在税额门槛、最高主刑与个人财产刑上均呈现结构性非对称。"
     scopeNote := "单位犯罪须符合总则第30条单位意志与单位利益要件。" },
   [.naturalPerson, .unitActor]⟩

@[legal_model] def smugglingActorKindTerms :
    LegalModel.EnumerationMapping smugglingActorKinds :=
  smugglingActorKinds.mapAtoms [
    ("根据情节轻重", .naturalPerson),
    ("单位犯前款罪的", .unitActor)]

/-- 单一走私罪名的完整法定刑配置：包含主刑档位、个人附加财产刑模式、是否对单位判处罚金、是否法定从重处罚，以及倍比罚金对应的精确整数分上下限。 -/
@[legal_model] structure SmugglingSentenceBand where
  custodial : SmugglingCustodialTier
  personalProperty : SmugglingPropertyPenalty
  unitFineRequired : Bool := false
  heavierWithinBand : Bool := false
  taxFineBoundsFen : Option (Nat × Nat) := none
  deriving DecidableEq, Repr

/-- 各主刑档位对应的定期自由刑整月闭区间 `Option (Nat × Nat)`：
`some (lo, hi)` 表示有期徒刑/拘役/管制定期刑整月闭区间 `[lo, hi]`（其中“十年以上有期徒刑或者无期徒刑”的定期徒刑部分单罪上限依总则第45条为 180 个月）；
`none` 表示该档仅配置无期徒刑（第151条第1款“情节特别严重的，处无期徒刑”），不存在定期自由刑幅度。 -/
@[legal_model] def smugglingFixedTermMonthBounds :
    LegalModel (SmugglingCustodialTier → Option (Nat × Nat)) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
        "本法所称以上、以下、以内，包括本数。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 151 "1"
          "走私武器、弹药、核材料或者伪造的货币的，处七年以上有期徒刑，并处罚金或者没收财产；情节特别严重的，处无期徒刑，并处没收财产；情节较轻的，处三年以上七年以下有期徒刑，并处罚金。",
        .relatedProvision, "三年以上七年以下为 36..84 个月，七年以上有期徒刑为 84..180 个月，特别严重档仅处无期徒刑（无定期刑区间）。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 151 "2"
          "走私国家禁止出口的文物、黄金、白银和其他贵重金属或者国家禁止进出口的珍贵动物及其制品的，处五年以上十年以下有期徒刑，并处罚金；情节特别严重的，处十年以上有期徒刑或者无期徒刑，并处没收财产；情节较轻的，处五年以下有期徒刑，并处罚金。",
        .relatedProvision, "五年以下为 0..60 个月，五年以上十年以下为 60..120 个月，十年以上或者无期徒刑的定期刑部分为 120..180 个月。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 151 "3"
          "走私珍稀植物及其制品等国家禁止进出口的其他货物、物品的，处五年以下有期徒刑或者拘役，并处或者单处罚金；情节严重的，处五年以上有期徒刑，并处罚金。",
        .relatedProvision, "五年以下或者拘役为 0..60 个月，五年以上有期徒刑单罪上限十五年即 60..180 个月。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "2"
          "单位犯前款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，处三年以下有期徒刑或者拘役；情节严重的，处三年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑。",
        .relatedProvision, "三年以下为 0..36 个月，三年以上十年以下为 36..120 个月，十年以上有期徒刑为 120..180 个月。"⟩]
     methods := [.literal, .systematic]
     conclusion := "依 1 年 = 12 个月、第99条含本数闭区间及总则单罪有期徒刑十五年（180个月）上限，十二档含定期刑的档位分别对应精确整月闭区间，第151条第1款无期徒刑专档返回 `none`。"
     scopeNote := "分则未写出下限年数之“X年以下”档位整月下限记为 0，管制/拘役/有期徒刑具体刑种起刑月数另依总则第38、42、45条。" },
   fun
   | .upToThreeYearsSurveillanceOrFine => some (0, 36)
   | .upToThreeYearsDetentionOrSurveillance => some (0, 36)
   | .upToThreeYearsOrDetention => some (0, 36)
   | .upToFiveYearsFixedTerm => some (0, 60)
   | .upToFiveYearsOrDetention => some (0, 60)
   | .threeToSevenYearsFixedTerm => some (36, 84)
   | .threeToTenYearsFixedTerm => some (36, 120)
   | .fiveToTenYearsFixedTerm => some (60, 120)
   | .fiveToFifteenYearsFixedTerm => some (60, 180)
   | .sevenToFifteenYearsFixedTerm => some (84, 180)
   | .tenToFifteenYearsFixedTerm => some (120, 180)
   | .tenYearsOrMoreOrLife => some (120, 180)
   | .lifeImprisonmentOnly => none⟩

/-- 核验给定整月数是否落入指定走私罪主刑档位的定期自由刑闭区间（含两端本数）。 -/
@[legal_model] def smugglingMonthsWithinTier :
    LegalModel (SmugglingCustodialTier → Nat → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
        "本法所称以上、以下、以内，包括本数。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "2"
          "单位犯前款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，处三年以下有期徒刑或者拘役；情节严重的，处三年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑。",
        .relatedProvision, "各档“以上”“以下”端点月数均包含在本档法定刑幅度之内。"⟩]
     methods := [.literal, .systematic]
     conclusion := "当档位具有定期自由刑区间 `[lo, hi]` 时，整月数 `m` 合法当且仅当 `lo ≤ m ∧ m ≤ hi`；纯无期徒刑档位不接受任何定期月数。"
     scopeNote := "无期徒刑适用资格由 `smugglingAllowsLife` 独立判定。" },
   fun tier months =>
     match smugglingFixedTermMonthBounds.expected tier with
     | some (lo, hi) => decide (lo ≤ months ∧ months ≤ hi)
     | none => false⟩

/-- 判定各主刑档位在法条明文上是否允许判处无期徒刑。 -/
@[legal_model] def smugglingAllowsLife :
    LegalModel (SmugglingCustodialTier → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 151 "1"
        "走私武器、弹药、核材料或者伪造的货币的，处七年以上有期徒刑，并处罚金或者没收财产；情节特别严重的，处无期徒刑，并处没收财产；情节较轻的，处三年以上七年以下有期徒刑，并处罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "1.3"
          "（三）走私货物、物品偷逃应缴税额特别巨大或者有其他特别严重情节的，处十年以上有期徒刑或者无期徒刑，并处偷逃应缴税额一倍以上五倍以下罚金或者没收财产。",
        .relatedProvision, "第151条第2款、第152条第1款、第153条第1款第3项均明文允许判处十年以上有期徒刑或者无期徒刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "2"
          "单位犯前款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，处三年以下有期徒刑或者拘役；情节严重的，处三年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑。",
        .relatedProvision, "第153条第2款特别严重档“处十年以上有期徒刑”、第151条第3款与第152条第2款“处五年以上有期徒刑”均不含无期徒刑。"⟩]
     methods := [.literal, .systematic]
     conclusion := "十三档主刑中唯有 `tenYearsOrMoreOrLife` 与 `lifeImprisonmentOnly` 两档允许适用无期徒刑；其余十一档（含 `tenToFifteenYearsFixedTerm`）均严格排除无期徒刑。"
     scopeNote := "《刑法修正案（八）》已全面废除第151条、第152条、第153条走私罪死刑，全节最高刑为无期徒刑。" },
   fun
   | .tenYearsOrMoreOrLife => true
   | .lifeImprisonmentOnly => true
   | _ => false⟩

/-- 第153条第1款“偷逃应缴税额一倍以上五倍以下罚金”的整数分闭区间计算：`[1 × evadedTaxFen, 5 × evadedTaxFen]`。 -/
@[legal_model] def taxMultipleFineBoundsFen :
    LegalModel (Nat → Nat × Nat) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "1.1"
        "（一）走私货物、物品偷逃应缴税额较大或者一年内曾因走私被给予二次行政处罚后又走私的，处三年以下有期徒刑或者拘役，并处偷逃应缴税额一倍以上五倍以下罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
          "本法所称以上、以下、以内，包括本数。",
        .relatedProvision, "一倍以上五倍以下包含 1 倍与 5 倍两端本数。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 52 "1"
          "判处罚金，应当根据犯罪情节决定罚金数额。",
        .relatedProvision, "总则第52条确立罚金裁量总原则，与分则第153条第1款倍比罚金公式在零税额或极低税额二次行政处罚后又走私场景下存在文义张力。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第153条第1款倍比罚金按文义直接映射为整数分闭区间 `(evadedTaxFen, 5 * evadedTaxFen)`，不做隐式保底截断。"
     scopeNote := "当 `evadedTaxFen = 0` 时文义区间坍缩为 `(0, 0)`，由专门反隐藏定理显式刻画。" },
   fun evadedTaxFen => (evadedTaxFen, 5 * evadedTaxFen)⟩

/-- 定理 1（第99条闭区间整月幅度充要刻画与无期徒刑资格严格界分）：
核验十三档主刑的精确闭区间月数、`smugglingMonthsWithinTier` 充要条件，以及 `tenToFifteenYearsFixedTerm`（单位走私普通货物最高档 `120..180` 个月）与
`tenYearsOrMoreOrLife`（自然人最高档可处无期）、`lifeImprisonmentOnly`（第151条第1款特别严重纯无期档）的严格界分。 -/
theorem art99SmugglingCustodialBounds_and_lifeEligibility_iff :
    (∀ tier months,
      smugglingMonthsWithinTier.expected tier months = true ↔
        ∃ lo hi, smugglingFixedTermMonthBounds.expected tier = some (lo, hi) ∧
          lo ≤ months ∧ months ≤ hi) ∧
    (∀ tier,
      smugglingAllowsLife.expected tier = true ↔
        tier = .tenYearsOrMoreOrLife ∨ tier = .lifeImprisonmentOnly) ∧
    smugglingFixedTermMonthBounds.expected .upToThreeYearsSurveillanceOrFine = some (0, 36) ∧
    smugglingFixedTermMonthBounds.expected .upToThreeYearsDetentionOrSurveillance = some (0, 36) ∧
    smugglingFixedTermMonthBounds.expected .upToThreeYearsOrDetention = some (0, 36) ∧
    smugglingFixedTermMonthBounds.expected .upToFiveYearsFixedTerm = some (0, 60) ∧
    smugglingFixedTermMonthBounds.expected .upToFiveYearsOrDetention = some (0, 60) ∧
    smugglingFixedTermMonthBounds.expected .threeToSevenYearsFixedTerm = some (36, 84) ∧
    smugglingFixedTermMonthBounds.expected .threeToTenYearsFixedTerm = some (36, 120) ∧
    smugglingFixedTermMonthBounds.expected .fiveToTenYearsFixedTerm = some (60, 120) ∧
    smugglingFixedTermMonthBounds.expected .fiveToFifteenYearsFixedTerm = some (60, 180) ∧
    smugglingFixedTermMonthBounds.expected .sevenToFifteenYearsFixedTerm = some (84, 180) ∧
    smugglingFixedTermMonthBounds.expected .tenToFifteenYearsFixedTerm = some (120, 180) ∧
    smugglingFixedTermMonthBounds.expected .tenYearsOrMoreOrLife = some (120, 180) ∧
    smugglingFixedTermMonthBounds.expected .lifeImprisonmentOnly = none ∧
    smugglingAllowsLife.expected .tenToFifteenYearsFixedTerm = false ∧
    smugglingAllowsLife.expected .fiveToFifteenYearsFixedTerm = false ∧
    smugglingAllowsLife.expected .sevenToFifteenYearsFixedTerm = false := by
  refine ⟨?_, ?_, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  · intro tier months
    cases tier <;>
      simp only [smugglingMonthsWithinTier, smugglingFixedTermMonthBounds, decide_eq_true_iff,
                 Option.some.injEq, Prod.mk.injEq, reduceCtorEq, false_and, exists_false] <;>
      (try exact ⟨fun ⟨h1, h2⟩ => ⟨_, _, ⟨rfl, rfl⟩, h1, h2⟩,
                  fun ⟨_, _, ⟨rfl, rfl⟩, h1, h2⟩ => ⟨h1, h2⟩⟩)
  · intro tier
    cases tier <;> decide

/-! ## 二、违禁品与特定管控物走私阶梯（《刑法》第151条、第152条 ×《法释〔2014〕10号》第1至15条、第24条第1款） -/

/-- 走私罪分则罪名与跨章转致罪名归属枚举（覆盖第151条三款、第152条两款、第153条、第347条走私毒品、第350条走私制毒物品）。 -/
@[legal_model, legal_non_action] inductive SmugglingOffenceCharge where
  | art151Para1WeaponsAmmoNuclearCounterfeit
  | art151Para2RelicsPreciousMetalsWildlife
  | art151Para3ProhibitedGoodsAndPlants
  | art152Para1ObsceneArticles
  | art152Para2Waste
  | art153OrdinaryGoods
  | art347SmugglingNarcotics
  | art350SmugglingPrecursors
  deriving DecidableEq, Repr

@[legal_model] def smugglingOffenceCharges :
    LegalModel (List SmugglingOffenceCharge) :=
  ⟨{ source := ⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
        "2014-09-10", 20, "1"⟩,
        "直接向走私人非法收购走私进口的货物、物品，在内海、领海、界河、界湖运输、收购、贩卖国家禁止进出口的物品，或者没有合法证明，在内海、领海、界河、界湖运输、收购、贩卖国家限制进出口的货物、物品，构成犯罪的，应当按照走私货物、物品的种类，分别依照刑法第一百五十一条、第一百五十二条、第一百五十三条、第三百四十七条、第三百五十条的规定定罪处罚。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 1, "1"⟩,
          "走私武器、弹药，具有下列情形之一的，可以认定为刑法第一百五十一条第一款规定的“情节较轻”：\n（一）走私以压缩气体等非火药为动力发射枪弹的枪支二支以上不满五支的；\n（二）走私气枪铅弹五百发以上不满二千五百发，或者其他子弹十发以上不满五十发的；\n（三）未达到上述数量标准，但属于犯罪集团的首要分子，使用特种车辆从事走私活动，或者走私的武器、弹药被用于实施犯罪等情形的；\n（四）走私各种口径在六十毫米以下常规炮弹、手榴弹或者枪榴弹等分别或者合计不满五枚的。"⟩,
        .relatedProvision, "刑法第一百五十一条第一款走私武器、弹药、核材料、伪造的货币罪。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 8, "1"⟩,
          "走私国家禁止出口的三级文物二件以下的，可以认定为刑法第一百五十一条第二款规定的“情节较轻”。"⟩,
        .relatedProvision, "刑法第一百五十一条第二款走私文物、贵重金属、珍贵动物、珍贵动物制品罪。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 5, "1"⟩,
          "走私国家禁止或者限制进出口的仿真枪、管制刀具，构成犯罪的，依照刑法第一百五十一条第三款的规定，以走私国家禁止进出口的货物、物品罪定罪处罚。具体的定罪量刑标准，适用本解释第十一条第一款第六、七项和第二款的规定。"⟩,
        .relatedProvision, "刑法第一百五十一条第三款走私国家禁止进出口的货物、物品罪。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 13, "1"⟩,
          "以牟利或者传播为目的，走私淫秽物品，达到下列数量之一的，可以认定为刑法第一百五十二条第一款规定的“情节较轻”：\n（一）走私淫秽录像带、影碟五十盘（张）以上不满一百盘（张）的；\n（二）走私淫秽录音带、音碟一百盘（张）以上不满二百盘（张）的；\n（三）走私淫秽扑克、书刊、画册一百副（册）以上不满二百副（册）的；\n（四）走私淫秽照片、画片五百张以上不满一千张的；\n（五）走私其他淫秽物品相当于上述数量的。"⟩,
        .relatedProvision, "刑法第一百五十二条第一款走私淫秽物品罪。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 4, "2"⟩,
          "走私报废或者无法组装并使用的各种弹药的弹头、弹壳，构成犯罪的，依照刑法第一百五十三条的规定，以走私普通货物、物品罪定罪处罚；属于废物的，依照刑法第一百五十二条第二款的规定，以走私废物罪定罪处罚。"⟩,
        .relatedProvision, "刑法第一百五十二条第二款走私废物罪与第一百五十三条走私普通货物、物品罪。"⟩]
     methods := [.literal, .systematic]
     conclusion := "《法释〔2014〕10号》将走私标的精确分流至第151条第1/2/3款、第152条第1/2款、第153条及第347条、第350条共八类定罪路径。"
     scopeNote := "第347条毒品与第350条制毒物品具体量刑梯度由毒品犯罪专门模块核验。" },
   [.art151Para1WeaponsAmmoNuclearCounterfeit,
    .art151Para2RelicsPreciousMetalsWildlife,
    .art151Para3ProhibitedGoodsAndPlants,
    .art152Para1ObsceneArticles,
    .art152Para2Waste,
    .art153OrdinaryGoods,
    .art347SmugglingNarcotics,
    .art350SmugglingPrecursors]⟩

@[legal_model] def smugglingOffenceChargeTerms :
    LegalModel.EnumerationMapping smugglingOffenceCharges :=
  smugglingOffenceCharges.mapAtoms [
    ("第一百五十一条第一款", .art151Para1WeaponsAmmoNuclearCounterfeit),
    ("第一百五十一条第二款", .art151Para2RelicsPreciousMetalsWildlife),
    ("第一百五十一条第三款", .art151Para3ProhibitedGoodsAndPlants),
    ("第一百五十二条第一款", .art152Para1ObsceneArticles),
    ("以走私废物罪", .art152Para2Waste),
    ("第一百五十三条", .art153OrdinaryGoods),
    ("第三百四十七条", .art347SmugglingNarcotics),
    ("第三百五十条", .art350SmugglingPrecursors)]

/-- 《法释〔2014〕10号》第4条界分的弹药弹头、弹壳三类技术鉴定状态。 -/
@[legal_model, legal_non_action] inductive BulletComponentAppraisal where
  | usableAmmunitionComponent
  | scrappedNonWasteOrdinaryGoods
  | scrappedClassifiedAsWaste
  deriving DecidableEq, Repr

@[legal_model] def bulletComponentAppraisals :
    LegalModel (List BulletComponentAppraisal) :=
  ⟨{ source := ⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
        "2014-09-10", 4, "2"⟩,
        "走私报废或者无法组装并使用的各种弹药的弹头、弹壳，构成犯罪的，依照刑法第一百五十三条的规定，以走私普通货物、物品罪定罪处罚；属于废物的，依照刑法第一百五十二条第二款的规定，以走私废物罪定罪处罚。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 4, "1"⟩,
          "走私各种弹药的弹头、弹壳，构成犯罪的，依照刑法第一百五十一条第一款的规定，以走私弹药罪定罪处罚。具体的定罪量刑标准，按照本解释第一条规定的数量标准的五倍执行。"⟩,
        .relatedProvision, "可组装使用的弹头、弹壳依走私弹药罪按第1条数量标准五倍定罪量刑。"⟩]
     methods := [.literal, .systematic]
     conclusion := "弹头、弹壳依技术部门鉴定严格区分为可组装使用组件、报废或无法组装使用的普通货物、以及属于废物的报废组件三类。"
     scopeNote := "技术鉴定主体依第4条第3款为国家有关技术部门。" },
   [.usableAmmunitionComponent,
    .scrappedNonWasteOrdinaryGoods,
    .scrappedClassifiedAsWaste]⟩

@[legal_model] def bulletComponentAppraisalTerms :
    LegalModel.EnumerationMapping bulletComponentAppraisals :=
  bulletComponentAppraisals.mapAtoms [
    ("以走私弹药罪", .usableAmmunitionComponent),
    ("报废或者无法组装并使用", .scrappedNonWasteOrdinaryGoods),
    ("属于废物的", .scrappedClassifiedAsWaste)]

/-- 《法释〔2014〕10号》第3条枪支散件折算：成套散件按 `1 : 1` 计整枪，非成套散件每满 `30` 件折算为一套成套散件（1 支枪支）。 -/
@[legal_model] def convertSmuggledGunParts :
    LegalModel (Nat → Nat → Nat) :=
  ⟨{ source := ⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
        "2014-09-10", 3, "1"⟩,
        "走私枪支散件，构成犯罪的，依照刑法第一百五十一条第一款的规定，以走私武器罪定罪处罚。成套枪支散件以相应数量的枪支计，非成套枪支散件以每三十件为一套枪支散件计。"⟩
     methods := [.literal]
     conclusion := "走私枪支散件折合整枪支数为 `completeSets + nonCompleteParts / 30`。"
     scopeNote := "不满 30 件的非成套散件余数不折算为整套，但具备犯罪集团首要分子等严重情节时仍受第1条第1款第3项规制。" },
   fun completeSets nonCompleteParts => completeSets + nonCompleteParts / 30⟩

/-- 《法释〔2014〕10号》第4条弹头、弹壳定罪路径与数量折算倍率：返回 `(适用罪名, 相对第1条弹药标准的数量倍数)`。 -/
@[legal_model] def routeBulletComponents :
    LegalModel (BulletComponentAppraisal → SmugglingOffenceCharge × Nat) :=
  ⟨{ source := ⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
        "2014-09-10", 4, "1"⟩,
        "走私各种弹药的弹头、弹壳，构成犯罪的，依照刑法第一百五十一条第一款的规定，以走私弹药罪定罪处罚。具体的定罪量刑标准，按照本解释第一条规定的数量标准的五倍执行。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 4, "2"⟩,
          "走私报废或者无法组装并使用的各种弹药的弹头、弹壳，构成犯罪的，依照刑法第一百五十三条的规定，以走私普通货物、物品罪定罪处罚；属于废物的，依照刑法第一百五十二条第二款的规定，以走私废物罪定罪处罚。"⟩,
        .relatedProvision, "报废或无法组装使用的弹头弹壳分流至第153条或第152条第2款。"⟩]
     methods := [.literal, .systematic]
     conclusion := "可用弹头弹壳归入第151条第1款走私弹药罪并按第1条标准的 5 倍执行；报废非废物归第153条，报废属废物归第152条第2款。"
     scopeNote := "报废弹头弹壳分流后按第153条偷逃税额或第152条第2款废物吨位标准核定。" },
   fun
   | .usableAmmunitionComponent => (.art151Para1WeaponsAmmoNuclearCounterfeit, 5)
   | .scrappedNonWasteOrdinaryGoods => (.art153OrdinaryGoods, 0)
   | .scrappedClassifiedAsWaste => (.art152Para2Waste, 0)⟩

/-- 《法释〔2014〕10号》第5条仿真枪、管制刀具分流输入事实。 -/
@[legal_model] structure ReplicaGunOrKnifeFacts where
  smugglingCommitted : FactStatus
  appraisedAsFirearm : FactStatus
  forProfitOrIllegalCrimePurpose : FactStatus
  hasOtherSeriousCircumstances : FactStatus
  minorNeedNoPenalty : FactStatus

/-- 《法释〔2014〕10号》第5条仿真枪、管制刀具罪名分流与从宽免罚判定：
返回 `(三值可罚状态, Option (分流罪名 × 是否具备第5条第2款从轻资格 × 是否具备免予刑事处罚资格))`。 -/
@[legal_model] def routeReplicaGunOrControlledKnife :
    LegalModel (ReplicaGunOrKnifeFacts → FactStatus × Option (SmugglingOffenceCharge × Bool × Bool)) :=
  ⟨{ source := ⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
        "2014-09-10", 5, "1"⟩,
        "走私国家禁止或者限制进出口的仿真枪、管制刀具，构成犯罪的，依照刑法第一百五十一条第三款的规定，以走私国家禁止进出口的货物、物品罪定罪处罚。具体的定罪量刑标准，适用本解释第十一条第一款第六、七项和第二款的规定。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 5, "2"⟩,
          "走私的仿真枪经鉴定为枪支，构成犯罪的，依照刑法第一百五十一条第一款的规定，以走私武器罪定罪处罚。不以牟利或者从事违法犯罪活动为目的，且无其他严重情节的，可以依法从轻处罚；情节轻微不需要判处刑罚的，可以免予刑事处罚。"⟩,
        .relatedProvision, "仿真枪经鉴定为枪支的升入第151条第1款走私武器罪，但非牟利非违法犯罪目的且无其他严重情节时可从轻或免予刑事处罚。"⟩]
     methods := [.literal, .systematic]
     conclusion := "未经鉴定为枪支的仿真枪与管制刀具按第151条第3款定罪；经鉴定为枪支的仿真枪按第151条第1款走私武器罪定罪，并在非牟利非违法犯罪目的且无其他严重情节时激活从轻或免罚通道。"
     scopeNote := "鉴定意见未决（`.undetermined`）时保留三值未决状态，不静默降格或升格。" },
   fun f =>
     match f.smugglingCommitted with
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)
     | .established =>
       match f.appraisedAsFirearm with
       | .undetermined => (.undetermined, none)
       | .negated => (.established, some (.art151Para3ProhibitedGoodsAndPlants, false, false))
       | .established =>
         let eligibleLeniency :=
           (f.forProfitOrIllegalCrimePurpose == .negated) &&
           (f.hasOtherSeriousCircumstances == .negated)
         let eligibleExemption := eligibleLeniency && (f.minorNeedNoPenalty == .established)
         (.established,
          some (.art151Para1WeaponsAmmoNuclearCounterfeit, eligibleLeniency, eligibleExemption))⟩

/-- 定理 2（《法释〔2014〕10号》第3至5条枪支散件 `30 : 1` 折算、弹头弹壳三路分流与仿真枪鉴定分流充要定理）：
完整刻画成套与非成套散件 `29/30/59/60` 件折算边界、可用弹头弹壳 `5` 倍折算与报废弹头弹壳向第153条/第152条第2款分流，
以及仿真枪经鉴定为枪支前后在第151条第3款与第151条第1款（含非牟利从宽免罚门槛）之间的精确切换。 -/
theorem art3GunPartsConversion_and_art4BulletComponents_art5ReplicaGun_routing_iff :
    (∀ complete nonComplete,
      convertSmuggledGunParts.expected complete nonComplete = complete + nonComplete / 30) ∧
    convertSmuggledGunParts.expected 0 29 = 0 ∧
    convertSmuggledGunParts.expected 0 30 = 1 ∧
    convertSmuggledGunParts.expected 1 59 = 2 ∧
    convertSmuggledGunParts.expected 1 60 = 3 ∧
    routeBulletComponents.expected .usableAmmunitionComponent =
      (.art151Para1WeaponsAmmoNuclearCounterfeit, 5) ∧
    routeBulletComponents.expected .scrappedNonWasteOrdinaryGoods =
      (.art153OrdinaryGoods, 0) ∧
    routeBulletComponents.expected .scrappedClassifiedAsWaste =
      (.art152Para2Waste, 0) ∧
    (∀ f : ReplicaGunOrKnifeFacts,
      (∃ res, routeReplicaGunOrControlledKnife.expected f = (.established, some res)) ↔
        f.smugglingCommitted = .established ∧
        (f.appraisedAsFirearm = .established ∨ f.appraisedAsFirearm = .negated)) ∧
    (∀ f : ReplicaGunOrKnifeFacts,
      routeReplicaGunOrControlledKnife.expected f =
        (.established, some (.art151Para3ProhibitedGoodsAndPlants, false, false)) ↔
        f.smugglingCommitted = .established ∧ f.appraisedAsFirearm = .negated) ∧
    (∀ f : ReplicaGunOrKnifeFacts,
      routeReplicaGunOrControlledKnife.expected f =
        (.established, some (.art151Para1WeaponsAmmoNuclearCounterfeit, true, true)) ↔
        f.smugglingCommitted = .established ∧
        f.appraisedAsFirearm = .established ∧
        f.forProfitOrIllegalCrimePurpose = .negated ∧
        f.hasOtherSeriousCircumstances = .negated ∧
        f.minorNeedNoPenalty = .established) := by
  refine ⟨fun _ _ => rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, ?_, ?_, ?_⟩
  · rintro ⟨sc, af, fp, os, mn⟩
    cases sc <;> cases af <;> simp [routeReplicaGunOrControlledKnife]
  · rintro ⟨sc, af, fp, os, mn⟩
    cases sc <;> cases af <;> simp [routeReplicaGunOrControlledKnife]
  · rintro ⟨sc, af, fp, os, mn⟩
    cases sc <;> cases af <;> cases fp <;> cases os <;> cases mn <;>
      decide

/-- 《刑法》第151条第1款与第2款、第152条第1款共用的三档情节轻重分级（情节较轻 / 基本档 / 情节特别严重或情节严重最高档）。 -/
@[legal_model, legal_non_action] inductive ContrabandThreeTierSeverity where
  | minorPlot
  | basicPlot
  | aggravatedTopPlot
  deriving DecidableEq, Repr

@[legal_model] def contrabandThreeTierSeverities :
    LegalModel (List ContrabandThreeTierSeverity) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 151 "1"
        "走私武器、弹药、核材料或者伪造的货币的，处七年以上有期徒刑，并处罚金或者没收财产；情节特别严重的，处无期徒刑，并处没收财产；情节较轻的，处三年以上七年以下有期徒刑，并处罚金。"
     methods := [.literal]
     conclusion := "第151条第1款、第2款及第152条第1款均采用“情节较轻—基本构成—情节特别严重（或情节严重）”三阶量刑结构。"
     scopeNote := "第151条第3款与第152条第2款则为两阶结构，不设“情节较轻”减档。" },
   [.minorPlot, .basicPlot, .aggravatedTopPlot]⟩

@[legal_model] def contrabandThreeTierSeverityTerms :
    LegalModel.EnumerationMapping contrabandThreeTierSeverities :=
  contrabandThreeTierSeverities.mapAtoms [
    ("情节较轻的", .minorPlot),
    ("处七年以上有期徒刑", .basicPlot),
    ("情节特别严重的", .aggravatedTopPlot)]

/-- 《刑法》第151条第1款走私武器、弹药、核材料（联读《法释〔2014〕10号》第1条、第3条、第24条第1款）事实输入。 -/
@[legal_model] structure WeaponsAmmoSmugglingFacts where
  actor : SmugglingActorKind
  actCommitted : FactStatus
  gunpowderGuns : Nat := 0
  nonGunpowderGuns : Nat := 0
  completeGunPartSets : Nat := 0
  nonCompleteGunParts : Nat := 0
  gunPartsAreGunpowderType : Bool := false
  airGunLeadPellets : Nat := 0
  otherBullets : Nat := 0
  shellsUnderOrEqual60mmOrGrenades : Nat := 0
  conventionalShellsOver60mm : Nat := 0
  massiveLethalityUnconventionalShells : Nat := 0
  nuclearMaterialInvolved : Bool := false
  nuclearEspeciallySerious : Bool := false
  hasSyndicateSpecialVehicleOrCrimeUsePlot : Bool := false

/-- 《刑法》第151条第1款走私武器、弹药、核材料定罪量刑模型（《法释〔2014〕10号》第1条、第3条、第24条第1款）：
完整覆盖枪支散件 `30 : 1` 折算、火药枪 1 支直入基本档（`84..180` 个月）与 `≥ 2` 支直入无期徒刑、压缩气体枪 `2/5/10` 支、
气枪铅弹 `500/2500/12500` 发、其他子弹 `10/50/250` 发、常规炮弹口径分界（`≤ 60mm` `1..4/5..9/≥10` vs `> 60mm` `1..4/≥5`）、
非常规炮弹 1 枚直入无期、核材料及集团首要分子/特种车辆/用于犯罪逐级升档与单位同标双罚。 -/
@[legal_model] def evaluateArt151Para1WeaponsAmmo :
    LegalModel (WeaponsAmmoSmugglingFacts → FactStatus × Option (ContrabandThreeTierSeverity × SmugglingSentenceBand)) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 151 "1"
        "走私武器、弹药、核材料或者伪造的货币的，处七年以上有期徒刑，并处罚金或者没收财产；情节特别严重的，处无期徒刑，并处没收财产；情节较轻的，处三年以上七年以下有期徒刑，并处罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 151 "4"
          "单位犯本条规定之罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照本条各款的规定处罚。",
        .relatedProvision, "单位犯第151条之罪对单位判处罚金，并对直接责任人员依照各款规定同标处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 1, "1"⟩,
          "走私武器、弹药，具有下列情形之一的，可以认定为刑法第一百五十一条第一款规定的“情节较轻”：\n（一）走私以压缩气体等非火药为动力发射枪弹的枪支二支以上不满五支的；\n（二）走私气枪铅弹五百发以上不满二千五百发，或者其他子弹十发以上不满五十发的；\n（三）未达到上述数量标准，但属于犯罪集团的首要分子，使用特种车辆从事走私活动，或者走私的武器、弹药被用于实施犯罪等情形的；\n（四）走私各种口径在六十毫米以下常规炮弹、手榴弹或者枪榴弹等分别或者合计不满五枚的。"⟩,
        .authoritativeInterpretation, "《法释〔2014〕10号》第1条第1款界定走私武器弹药“情节较轻”（36..84个月+罚金）标准。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 1, "2"⟩,
          "具有下列情形之一的，依照刑法第一百五十一条第一款的规定处七年以上有期徒刑，并处罚金或者没收财产：\n（一）走私以火药为动力发射枪弹的枪支一支，或者以压缩气体等非火药为动力发射枪弹的枪支五支以上不满十支的；\n（二）走私第一款第二项规定的弹药，数量在该项规定的最高数量以上不满最高数量五倍的；\n（三）走私各种口径在六十毫米以下常规炮弹、手榴弹或者枪榴弹等分别或者合计达到五枚以上不满十枚，或者各种口径超过六十毫米以上常规炮弹合计不满五枚的；\n（四）达到第一款第一、二、四项规定的数量标准，且属于犯罪集团的首要分子，使用特种车辆从事走私活动，或者走私的武器、弹药被用于实施犯罪等情形的。"⟩,
        .authoritativeInterpretation, "《法释〔2014〕10号》第1条第2款界定基本档（84..180个月+罚金或没收财产）标准。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 1, "3"⟩,
          "具有下列情形之一的，应当认定为刑法第一百五十一条第一款规定的“情节特别严重”：\n（一）走私第二款第一项规定的枪支，数量超过该项规定的数量标准的；\n（二）走私第一款第二项规定的弹药，数量在该项规定的最高数量标准五倍以上的；\n（三）走私第二款第三项规定的弹药，数量超过该项规定的数量标准，或者走私具有巨大杀伤力的非常规炮弹一枚以上的；\n（四）达到第二款第一项至第三项规定的数量标准，且属于犯罪集团的首要分子，使用特种车辆从事走私活动，或者走私的武器、弹药被用于实施犯罪等情形的。"⟩,
        .authoritativeInterpretation, "《法释〔2014〕10号》第1条第3款界定“情节特别严重”（无期徒刑+没收财产）标准。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 24, "1"⟩,
          "单位犯刑法第一百五十一条、第一百五十二条规定之罪，依照本解释规定的标准定罪处罚。"⟩,
        .authoritativeInterpretation, "单位犯第151条、第152条之罪适用与自然人一致的定罪量刑数量数额标准。"⟩]
     methods := [.literal, .systematic]
     conclusion := "武器弹药核材料走私依折算后枪支弹药数量与严重情节精准落入 36..84 个月、84..180 个月或纯无期徒刑三档；单位犯罪与自然人适用同一数量门槛并实行双罚。"
     scopeNote := "火药枪 1 支即入 84..180 个月基本档，不适用“情节较轻”档位。" },
   fun f =>
     match f.actCommitted with
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)
     | .established =>
       let convertedGuns := convertSmuggledGunParts.expected f.completeGunPartSets f.nonCompleteGunParts
       let totalGunpowder :=
         f.gunpowderGuns + (if f.gunPartsAreGunpowderType then convertedGuns else 0)
       let totalNonGunpowder :=
         f.nonGunpowderGuns + (if f.gunPartsAreGunpowderType then 0 else convertedGuns)
       let unitFine := f.actor == .unitActor
       let rawTop :=
         decide (2 ≤ totalGunpowder ∨ 10 ≤ totalNonGunpowder ∨
                 12_500 ≤ f.airGunLeadPellets ∨ 250 ≤ f.otherBullets ∨
                 10 ≤ f.shellsUnderOrEqual60mmOrGrenades ∨ 5 ≤ f.conventionalShellsOver60mm ∨
                 1 ≤ f.massiveLethalityUnconventionalShells) ||
         (f.nuclearMaterialInvolved && f.nuclearEspeciallySerious)
       let rawBasicQty :=
         decide (totalGunpowder = 1 ∨ (5 ≤ totalNonGunpowder ∧ totalNonGunpowder < 10) ∨
                 (2_500 ≤ f.airGunLeadPellets ∧ f.airGunLeadPellets < 12_500) ∨
                 (50 ≤ f.otherBullets ∧ f.otherBullets < 250) ∨
                 (5 ≤ f.shellsUnderOrEqual60mmOrGrenades ∧ f.shellsUnderOrEqual60mmOrGrenades < 10) ∨
                 (1 ≤ f.conventionalShellsOver60mm ∧ f.conventionalShellsOver60mm < 5))
       let rawMinorQty :=
         decide ((2 ≤ totalNonGunpowder ∧ totalNonGunpowder < 5) ∨
                 (500 ≤ f.airGunLeadPellets ∧ f.airGunLeadPellets < 2_500) ∨
                 (10 ≤ f.otherBullets ∧ f.otherBullets < 50) ∨
                 (1 ≤ f.shellsUnderOrEqual60mmOrGrenades ∧ f.shellsUnderOrEqual60mmOrGrenades < 5))
       let anySubThresholdWeaponOrAmmo :=
         decide (1 ≤ totalNonGunpowder ∨ 1 ≤ f.airGunLeadPellets ∨ 1 ≤ f.otherBullets ∨
                 1 ≤ f.nonCompleteGunParts)
       if rawTop || ((rawBasicQty || f.nuclearMaterialInvolved) && f.hasSyndicateSpecialVehicleOrCrimeUsePlot) then
         (.established,
          some (.aggravatedTopPlot,
                { custodial := .lifeImprisonmentOnly
                  personalProperty := .mandatoryConfiscation
                  unitFineRequired := unitFine }))
       else if rawBasicQty || f.nuclearMaterialInvolved ||
               (rawMinorQty && f.hasSyndicateSpecialVehicleOrCrimeUsePlot) then
         (.established,
          some (.basicPlot,
                { custodial := .sevenToFifteenYearsFixedTerm
                  personalProperty := .concurrentFineOrConfiscation
                  unitFineRequired := unitFine }))
       else if rawMinorQty || (anySubThresholdWeaponOrAmmo && f.hasSyndicateSpecialVehicleOrCrimeUsePlot) then
         (.established,
          some (.minorPlot,
                { custodial := .threeToSevenYearsFixedTerm
                  personalProperty := .concurrentFine
                  unitFineRequired := unitFine }))
       else
         (.negated, none)⟩

/-- 定理 3（第151条第1款走私武器弹药核材料三阶量刑、火药枪直入基本档与五倍升档边界定理）：
证明：(1) 火药动力枪支 1 支直接进入 `84..180` 个月基本档（跳过情节较轻），2 支直接进入纯无期徒刑+没收财产档；
(2) 非火药压缩气体枪支 `1/2/5/10` 支、气枪铅弹 `499/500/2499/2500/12499/12500` 发、其他子弹 `9/10/49/50/249/250` 发精确遵循五倍升档与闭区间边界；
(3) 具备集团首要分子、特种车辆或走私武器被用于实施犯罪情节时，未达标数量入情节较轻、较轻数量升基本档、基本数量升无期徒刑。 -/
theorem art151Para1WeaponsAmmo_threeTierLadder_and_plotStepUp_iff :
    -- 火药枪 1 支直入基本档（84..180个月），2 支直入纯无期徒刑
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, gunpowderGuns := 1 } =
      (.established, some (.basicPlot, ⟨.sevenToFifteenYearsFixedTerm, .concurrentFineOrConfiscation, false, false, none⟩)) ∧
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, gunpowderGuns := 2 } =
      (.established, some (.aggravatedTopPlot, ⟨.lifeImprisonmentOnly, .mandatoryConfiscation, false, false, none⟩)) ∧
    -- 压缩气体枪 1 / 2 / 4 / 5 / 9 / 10 支边界及散件折算协同
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, nonGunpowderGuns := 1 } =
      (.negated, none) ∧
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, nonGunpowderGuns := 2 } =
      (.established, some (.minorPlot, ⟨.threeToSevenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, nonGunpowderGuns := 4, nonCompleteGunParts := 30 } =
      (.established, some (.basicPlot, ⟨.sevenToFifteenYearsFixedTerm, .concurrentFineOrConfiscation, false, false, none⟩)) ∧
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, nonGunpowderGuns := 10 } =
      (.established, some (.aggravatedTopPlot, ⟨.lifeImprisonmentOnly, .mandatoryConfiscation, false, false, none⟩)) ∧
    -- 气枪铅弹 499 / 500 / 2500 / 12500 与其他子弹 9 / 10 / 50 / 250 五倍梯度
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, airGunLeadPellets := 499, otherBullets := 9 } =
      (.negated, none) ∧
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, airGunLeadPellets := 500 } =
      (.established, some (.minorPlot, ⟨.threeToSevenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, airGunLeadPellets := 2_500 } =
      (.established, some (.basicPlot, ⟨.sevenToFifteenYearsFixedTerm, .concurrentFineOrConfiscation, false, false, none⟩)) ∧
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, airGunLeadPellets := 12_500 } =
      (.established, some (.aggravatedTopPlot, ⟨.lifeImprisonmentOnly, .mandatoryConfiscation, false, false, none⟩)) ∧
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, otherBullets := 10 } =
      (.established, some (.minorPlot, ⟨.threeToSevenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, otherBullets := 50 } =
      (.established, some (.basicPlot, ⟨.sevenToFifteenYearsFixedTerm, .concurrentFineOrConfiscation, false, false, none⟩)) ∧
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, otherBullets := 250 } =
      (.established, some (.aggravatedTopPlot, ⟨.lifeImprisonmentOnly, .mandatoryConfiscation, false, false, none⟩)) ∧
    -- 炮弹口径分界（≤60mm 1枚较轻/5枚基本/10枚无期；>60mm 1枚直入基本/5枚无期；非常规炮弹 1枚直入无期）与情节逐档递升
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, shellsUnderOrEqual60mmOrGrenades := 4 } =
      (.established, some (.minorPlot, ⟨.threeToSevenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, shellsUnderOrEqual60mmOrGrenades := 5 } =
      (.established, some (.basicPlot, ⟨.sevenToFifteenYearsFixedTerm, .concurrentFineOrConfiscation, false, false, none⟩)) ∧
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, shellsUnderOrEqual60mmOrGrenades := 10 } =
      (.established, some (.aggravatedTopPlot, ⟨.lifeImprisonmentOnly, .mandatoryConfiscation, false, false, none⟩)) ∧
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, conventionalShellsOver60mm := 1 } =
      (.established, some (.basicPlot, ⟨.sevenToFifteenYearsFixedTerm, .concurrentFineOrConfiscation, false, false, none⟩)) ∧
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, conventionalShellsOver60mm := 5 } =
      (.established, some (.aggravatedTopPlot, ⟨.lifeImprisonmentOnly, .mandatoryConfiscation, false, false, none⟩)) ∧
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, massiveLethalityUnconventionalShells := 1 } =
      (.established, some (.aggravatedTopPlot, ⟨.lifeImprisonmentOnly, .mandatoryConfiscation, false, false, none⟩)) ∧
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, nonGunpowderGuns := 1,
        hasSyndicateSpecialVehicleOrCrimeUsePlot := true } =
      (.established, some (.minorPlot, ⟨.threeToSevenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .naturalPerson, actCommitted := .established, nonGunpowderGuns := 2,
        hasSyndicateSpecialVehicleOrCrimeUsePlot := true } =
      (.established, some (.basicPlot, ⟨.sevenToFifteenYearsFixedTerm, .concurrentFineOrConfiscation, false, false, none⟩)) ∧
    evaluateArt151Para1WeaponsAmmo.expected
      { actor := .unitActor, actCommitted := .established, gunpowderGuns := 1,
        hasSyndicateSpecialVehicleOrCrimeUsePlot := true } =
      (.established, some (.aggravatedTopPlot, ⟨.lifeImprisonmentOnly, .mandatoryConfiscation, true, false, none⟩)) := by
  repeat' (first | rfl | constructor)

/-- 《刑法》第151条第1款走私伪造的货币（联读《法释〔2014〕10号》第6条、第7条、第24条第1款）事实输入。 -/
@[legal_model] structure CounterfeitCurrencySmugglingFacts where
  actor : SmugglingActorKind
  actCommitted : FactStatus
  isCirculatingDomesticOrForeignCurrency : FactStatus
  rmbConvertedAmountFen : Nat
  noteOrCoinPieces : Nat
  flowedIntoMarket : Bool := false
  hasSyndicateOrSpecialVehiclePlot : Bool := false

/-- 《刑法》第151条第1款走私伪造的货币定罪量刑模型（《法释〔2014〕10号》第6条、第7条）：
以整数“分”精确刻画 `200,000` 分（2千元）、`2,000,000` 分（2万元）、`20,000,000` 分（20万元）及 `200 / 2,000 / 20,000` 张（枚）的十倍几何阶梯，
以及伪造货币“流入市场”在较轻档与基本档的双级升档效应。 -/
@[legal_model] def evaluateArt151Para1CounterfeitCurrency :
    LegalModel (CounterfeitCurrencySmugglingFacts → FactStatus × Option (ContrabandThreeTierSeverity × SmugglingSentenceBand)) :=
  ⟨{ source := ⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
        "2014-09-10", 6, "1"⟩,
        "走私伪造的货币，数额在二千元以上不满二万元，或者数量在二百张（枚）以上不满二千张（枚）的，可以认定为刑法第一百五十一条第一款规定的“情节较轻”。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 6, "2"⟩,
          "具有下列情形之一的，依照刑法第一百五十一条第一款的规定处七年以上有期徒刑，并处罚金或者没收财产：\n（一）走私数额在二万元以上不满二十万元，或者数量在二千张（枚）以上不满二万张（枚）的；\n（二）走私数额或者数量达到第一款规定的标准，且具有走私的伪造货币流入市场等情节的。"⟩,
        .relatedProvision, "数额2万..20万元或2000..20000张（枚），或达较轻标准且流入市场的，处七年以上有期徒刑。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 6, "3"⟩,
          "具有下列情形之一的，应当认定为刑法第一百五十一条第一款规定的“情节特别严重”：\n（一）走私数额在二十万元以上，或者数量在二万张（枚）以上的；\n（二）走私数额或者数量达到第二款第一项规定的标准，且属于犯罪集团的首要分子，使用特种车辆从事走私活动，或者走私的伪造货币流入市场等情形的。"⟩,
        .relatedProvision, "数额20万元以上或20000张（枚）以上，或达基本数量标准且具集团首要分子/特种车辆/流入市场情节的，处无期徒刑并处没收财产。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 7, "1"⟩,
          "刑法第一百五十一条第一款规定的“货币”，包括正在流通的人民币和境外货币。伪造的境外货币数额，折合成人民币计算。"⟩,
        .relatedProvision, "仅限正在流通的人民币和境外货币，境外假币折合人民币计算。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 151 "1"
          "走私武器、弹药、核材料或者伪造的货币的，处七年以上有期徒刑，并处罚金或者没收财产；情节特别严重的，处无期徒刑，并处没收财产；情节较轻的，处三年以上七年以下有期徒刑，并处罚金。",
        .relatedProvision, "第151条第1款假币走私三档法定刑配置。"⟩]
     methods := [.literal, .systematic]
     conclusion := "假币走私以正在流通货币为前提，按 `20万分 / 200万分 / 2000万分` 与 `200 / 2000 / 20000` 张（枚）析取触发三档法定刑，流入市场在第一档与第二档均产生升档效力。"
     scopeNote := "已停止流通的旧版作废货币不属于第7条“正在流通”货币范围。" },
   fun f =>
     match f.actCommitted.and f.isCirculatingDomesticOrForeignCurrency with
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)
     | .established =>
       let unitFine := f.actor == .unitActor
       let reachesTopQty := decide (20_000_000 ≤ f.rmbConvertedAmountFen ∨ 20_000 ≤ f.noteOrCoinPieces)
       let reachesBasicQty :=
         decide ((2_000_000 ≤ f.rmbConvertedAmountFen ∧ f.rmbConvertedAmountFen < 20_000_000) ∨
                 (2_000 ≤ f.noteOrCoinPieces ∧ f.noteOrCoinPieces < 20_000))
       let reachesMinorQty :=
         decide ((200_000 ≤ f.rmbConvertedAmountFen ∧ f.rmbConvertedAmountFen < 2_000_000) ∨
                 (200 ≤ f.noteOrCoinPieces ∧ f.noteOrCoinPieces < 2_000))
       if reachesTopQty || (reachesBasicQty && (f.flowedIntoMarket || f.hasSyndicateOrSpecialVehiclePlot)) then
         (.established,
          some (.aggravatedTopPlot,
                { custodial := .lifeImprisonmentOnly
                  personalProperty := .mandatoryConfiscation
                  unitFineRequired := unitFine }))
       else if reachesBasicQty || (reachesMinorQty && f.flowedIntoMarket) then
         (.established,
          some (.basicPlot,
                { custodial := .sevenToFifteenYearsFixedTerm
                  personalProperty := .concurrentFineOrConfiscation
                  unitFineRequired := unitFine }))
       else if reachesMinorQty then
         (.established,
          some (.minorPlot,
                { custodial := .threeToSevenYearsFixedTerm
                  personalProperty := .concurrentFine
                  unitFineRequired := unitFine }))
       else
         (.negated, none)⟩

/-- 定理 4（第151条第1款假币走私十倍几何阶梯、流通性门槛与流入市场升档充要定理）：
精确核验正在流通要件、`200,000 / 2,000,000 / 20,000,000` 分与 `200 / 2,000 / 20,000` 张（枚）全套充要条件及边缘分界。 -/
theorem art151Para1CounterfeitCurrency_tenfoldLadder_and_marketInflow_iff :
    (∀ f : CounterfeitCurrencySmugglingFacts,
      f.isCirculatingDomesticOrForeignCurrency = .negated →
        evaluateArt151Para1CounterfeitCurrency.expected f = (.negated, none)) ∧
    (∀ f : CounterfeitCurrencySmugglingFacts,
      f.actCommitted = .established →
      f.isCirculatingDomesticOrForeignCurrency = .established →
      (evaluateArt151Para1CounterfeitCurrency.expected f = (.negated, none) ↔
        f.rmbConvertedAmountFen < 200_000 ∧ f.noteOrCoinPieces < 200)) ∧
    evaluateArt151Para1CounterfeitCurrency.expected
      { actor := .naturalPerson, actCommitted := .established,
        isCirculatingDomesticOrForeignCurrency := .established,
        rmbConvertedAmountFen := 199_999, noteOrCoinPieces := 199 } =
      (.negated, none) ∧
    evaluateArt151Para1CounterfeitCurrency.expected
      { actor := .naturalPerson, actCommitted := .established,
        isCirculatingDomesticOrForeignCurrency := .established,
        rmbConvertedAmountFen := 200_000, noteOrCoinPieces := 0 } =
      (.established, some (.minorPlot, ⟨.threeToSevenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt151Para1CounterfeitCurrency.expected
      { actor := .naturalPerson, actCommitted := .established,
        isCirculatingDomesticOrForeignCurrency := .established,
        rmbConvertedAmountFen := 200_000, noteOrCoinPieces := 0, flowedIntoMarket := true } =
      (.established, some (.basicPlot, ⟨.sevenToFifteenYearsFixedTerm, .concurrentFineOrConfiscation, false, false, none⟩)) ∧
    evaluateArt151Para1CounterfeitCurrency.expected
      { actor := .naturalPerson, actCommitted := .established,
        isCirculatingDomesticOrForeignCurrency := .established,
        rmbConvertedAmountFen := 1_999_999, noteOrCoinPieces := 2_000 } =
      (.established, some (.basicPlot, ⟨.sevenToFifteenYearsFixedTerm, .concurrentFineOrConfiscation, false, false, none⟩)) ∧
    evaluateArt151Para1CounterfeitCurrency.expected
      { actor := .naturalPerson, actCommitted := .established,
        isCirculatingDomesticOrForeignCurrency := .established,
        rmbConvertedAmountFen := 2_000_000, noteOrCoinPieces := 0, flowedIntoMarket := true } =
      (.established, some (.aggravatedTopPlot, ⟨.lifeImprisonmentOnly, .mandatoryConfiscation, false, false, none⟩)) ∧
    evaluateArt151Para1CounterfeitCurrency.expected
      { actor := .naturalPerson, actCommitted := .established,
        isCirculatingDomesticOrForeignCurrency := .established,
        rmbConvertedAmountFen := 20_000_000, noteOrCoinPieces := 0 } =
      (.established, some (.aggravatedTopPlot, ⟨.lifeImprisonmentOnly, .mandatoryConfiscation, false, false, none⟩)) ∧
    evaluateArt151Para1CounterfeitCurrency.expected
      { actor := .naturalPerson, actCommitted := .established,
        isCirculatingDomesticOrForeignCurrency := .established,
        rmbConvertedAmountFen := 19_999_999, noteOrCoinPieces := 20_000 } =
      (.established, some (.aggravatedTopPlot, ⟨.lifeImprisonmentOnly, .mandatoryConfiscation, false, false, none⟩)) := by
  refine ⟨?_, ?_, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  · rintro ⟨actor, act, circ, amt, pcs, mkt, plot⟩ rfl
    cases act <;> rfl
  · rintro ⟨actor, act, circ, amt, pcs, mkt, plot⟩ rfl rfl
    dsimp only [evaluateArt151Para1CounterfeitCurrency, FactStatus.and]
    by_cases hTop : 20_000_000 ≤ amt ∨ 20_000 ≤ pcs
    · simp [hTop]; omega
    · by_cases hBasic : (2_000_000 ≤ amt ∧ amt < 20_000_000) ∨ (2_000 ≤ pcs ∧ pcs < 20_000)
      · cases mkt <;> cases plot <;> simp [hTop, hBasic] <;> omega
      · by_cases hMinor : (200_000 ≤ amt ∧ amt < 2_000_000) ∨ (200 ≤ pcs ∧ pcs < 2_000)
        · cases mkt <;> simp [hTop, hBasic, hMinor] <;> omega
        · simp [hTop, hBasic, hMinor]; omega

/-- 跨境走私方向枚举：进境（进口）vs 出境（出口），用于精确区分第151条第2款“国家禁止出口的文物、贵重金属”与“国家禁止进出口的珍贵动物”及第152条第2款“境外废物运输进境”。 -/
@[legal_model, legal_non_action] inductive BorderDirection where
  | inboundImport
  | outboundExport
  deriving DecidableEq, Repr

@[legal_model] def borderDirections :
    LegalModel (List BorderDirection) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 151 "2"
        "走私国家禁止出口的文物、黄金、白银和其他贵重金属或者国家禁止进出口的珍贵动物及其制品的，处五年以上十年以下有期徒刑，并处罚金；情节特别严重的，处十年以上有期徒刑或者无期徒刑，并处没收财产；情节较轻的，处五年以下有期徒刑，并处罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 152 "2"
          "逃避海关监管将境外固体废物、液态废物和气态废物运输进境，情节严重的，处五年以下有期徒刑，并处或者单处罚金；情节特别严重的，处五年以上有期徒刑，并处罚金。",
        .relatedProvision, "第152条第2款严格限定为将境外废物运输进境。"⟩]
     methods := [.literal, .systematic]
     conclusion := "走私犯罪在跨境方向上严格区分进境（进口）与出境（出口）：文物与贵重金属仅处罚禁止出口，境外废物仅处罚运输进境，珍贵动物与禁止进出口货物则双向规制。"
     scopeNote := "进境非禁止进口文物若偷逃应缴税额，另依第153条普通货物物品核验。" },
   [.inboundImport, .outboundExport]⟩

@[legal_model] def borderDirectionTerms :
    LegalModel.EnumerationMapping borderDirections :=
  borderDirections.mapAtoms [
    ("运输进境", .inboundImport),
    ("禁止出口", .outboundExport)]

/-- 《刑法》第151条第2款走私国家禁止出口的文物（含《法释〔2014〕10号》第8条及第12条第2款具有科学价值的古脊椎动物化石、古人类化石）事实输入。 -/
@[legal_model] structure CulturalRelicsSmugglingFacts where
  actor : SmugglingActorKind
  direction : BorderDirection
  actCommitted : FactStatus
  gradeOneRelics : Nat := 0
  gradeTwoRelics : Nat := 0
  gradeThreeRelics : Nat := 0
  scientificVertebrateOrHumanFossilGrade : Option Nat := none
  severeDamageOrIrrecoverable : Bool := false
  hasSyndicateOrSpecialVehiclePlot : Bool := false

/-- 《刑法》第151条第2款走私文物定罪量刑模型（《法释〔2014〕10号》第8条、第12条第2款）：
严格执行“禁止出口”方向门槛（进境不构成本罪）、一级文物 1 件直升“情节特别严重”（`≥ 120` 个月或无期+没收财产）、
二级文物 `1..2` 件直入基本档（`60..120` 个月+罚金）与 `≥ 3` 件升特别严重、三级文物 `1..2` 件较轻（`0..60` 个月+罚金，毁损无法追回升基本档）、
`3..8` 件基本档与 `≥ 9` 件升特别严重，以及第12条第2款具有科学价值的古脊椎动物/古人类化石按走私文物定罪处罚。 -/
@[legal_model] def evaluateArt151Para2CulturalRelics :
    LegalModel (CulturalRelicsSmugglingFacts → FactStatus × Option (ContrabandThreeTierSeverity × SmugglingSentenceBand)) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 151 "2"
        "走私国家禁止出口的文物、黄金、白银和其他贵重金属或者国家禁止进出口的珍贵动物及其制品的，处五年以上十年以下有期徒刑，并处罚金；情节特别严重的，处十年以上有期徒刑或者无期徒刑，并处没收财产；情节较轻的，处五年以下有期徒刑，并处罚金。"
     supporting := [
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 8, "1"⟩,
          "走私国家禁止出口的三级文物二件以下的，可以认定为刑法第一百五十一条第二款规定的“情节较轻”。"⟩,
        .authoritativeInterpretation, "三级文物 1..2 件且无严重毁损或无法追回情节的为情节较轻（0..60个月+罚金）。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 8, "2"⟩,
          "具有下列情形之一的，依照刑法第一百五十一条第二款的规定处五年以上十年以下有期徒刑，并处罚金：\n（一）走私国家禁止出口的二级文物不满三件，或者三级文物三件以上不满九件的；\n（二）走私国家禁止出口的三级文物不满三件，且具有造成文物严重毁损或者无法追回等情节的。"⟩,
        .authoritativeInterpretation, "二级文物 1..2 件、三级文物 3..8 件，或三级文物 1..2 件伴严重毁损/无法追回的处 60..120 个月并处罚金。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 8, "3"⟩,
          "具有下列情形之一的，应当认定为刑法第一百五十一条第二款规定的“情节特别严重”：\n（一）走私国家禁止出口的一级文物一件以上，或者二级文物三件以上，或者三级文物九件以上的；\n（二）走私国家禁止出口的文物达到第二款第一项规定的数量标准，且属于犯罪集团的首要分子，使用特种车辆从事走私活动，或者造成文物严重毁损、无法追回等情形的。"⟩,
        .authoritativeInterpretation, "一级 1 件、二级 3 件、三级 9 件（1:3:9 级别比）或达基本数量且具法定加重情节的处十年以上或无期并处没收财产。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 12, "2"⟩,
          "本解释规定的“古生物化石”，按照《古生物化石保护条例》的规定予以认定。走私具有科学价值的古脊椎动物化石、古人类化石，构成犯罪的，依照刑法第一百五十一条第二款的规定，以走私文物罪定罪处罚。"⟩,
        .authoritativeInterpretation, "具有科学价值的古脊椎动物化石、古人类化石转依第151条第2款走私文物罪定罪处罚。"⟩]
     methods := [.literal, .systematic]
     conclusion := "走私文物罪仅规制出境方向，按一级 1 件、二级 3 件、三级 9 件的 `1 : 3 : 9` 梯度配置三档法定刑，并将具有科学价值的古脊椎动物/古人类化石纳入本款。"
     scopeNote := "一般保护或重点保护的非古脊椎动物/非古人类古生物化石另归第151条第3款（《法释〔2014〕10号》第11条第1款第2项）。" },
   fun f =>
     if f.direction == .inboundImport then
       (.negated, none)
     else
       match f.actCommitted with
       | .negated => (.negated, none)
       | .undetermined => (.undetermined, none)
       | .established =>
         let g1 := f.gradeOneRelics + (if f.scientificVertebrateOrHumanFossilGrade == some 1 then 1 else 0)
         let g2 := f.gradeTwoRelics + (if f.scientificVertebrateOrHumanFossilGrade == some 2 then 1 else 0)
         let g3 := f.gradeThreeRelics + (if f.scientificVertebrateOrHumanFossilGrade == some 3 then 1 else 0)
         let unitFine := f.actor == .unitActor
         let rawTop := decide (1 ≤ g1 ∨ 3 ≤ g2 ∨ 9 ≤ g3)
         let rawBasicQty := decide ((1 ≤ g2 ∧ g2 < 3) ∨ (3 ≤ g3 ∧ g3 < 9))
         let rawMinorQty := decide (1 ≤ g3 ∧ g3 ≤ 2)
         if rawTop || (rawBasicQty && (f.hasSyndicateOrSpecialVehiclePlot || f.severeDamageOrIrrecoverable)) then
           (.established,
            some (.aggravatedTopPlot,
                  { custodial := .tenYearsOrMoreOrLife
                    personalProperty := .mandatoryConfiscation
                    unitFineRequired := unitFine }))
         else if rawBasicQty || (rawMinorQty && f.severeDamageOrIrrecoverable) then
           (.established,
            some (.basicPlot,
                  { custodial := .fiveToTenYearsFixedTerm
                    personalProperty := .concurrentFine
                    unitFineRequired := unitFine }))
         else if rawMinorQty then
           (.established,
            some (.minorPlot,
                  { custodial := .upToFiveYearsFixedTerm
                    personalProperty := .concurrentFine
                    unitFineRequired := unitFine }))
         else
           (.negated, none)⟩

/-- 定理 5（第151条第2款走私文物出境限定、`1 : 3 : 9` 级别折算与科学价值古脊椎/古人类化石转致充要定理）：
证明：(1) 进境方向一律不构成走私文物罪；(2) 出境方向上一级文物 1 件直升 `≥ 120` 个月/无期+没收财产，二级文物 1 件直入 `60..120` 个月基本档，
三级文物 `1..2` 件入 `0..60` 个月较轻档（伴严重毁损或无法追回则升基本档）、`3..8` 件入基本档、`9` 件入特别严重档；
(3) 具有科学价值的古脊椎动物/古人类化石按对应级别同构触发走私文物罪。 -/
theorem art151Para2CulturalRelics_oneThreeNineGradeLadder_and_fossilBridge_iff :
    (∀ f : CulturalRelicsSmugglingFacts,
      f.direction = .inboundImport →
        evaluateArt151Para2CulturalRelics.expected f = (.negated, none)) ∧
    -- 1 : 3 : 9 精确级别比
    evaluateArt151Para2CulturalRelics.expected
      { actor := .naturalPerson, direction := .outboundExport, actCommitted := .established, gradeOneRelics := 1 } =
      (.established, some (.aggravatedTopPlot, ⟨.tenYearsOrMoreOrLife, .mandatoryConfiscation, false, false, none⟩)) ∧
    evaluateArt151Para2CulturalRelics.expected
      { actor := .naturalPerson, direction := .outboundExport, actCommitted := .established, gradeTwoRelics := 2 } =
      (.established, some (.basicPlot, ⟨.fiveToTenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt151Para2CulturalRelics.expected
      { actor := .naturalPerson, direction := .outboundExport, actCommitted := .established, gradeTwoRelics := 3 } =
      (.established, some (.aggravatedTopPlot, ⟨.tenYearsOrMoreOrLife, .mandatoryConfiscation, false, false, none⟩)) ∧
    evaluateArt151Para2CulturalRelics.expected
      { actor := .naturalPerson, direction := .outboundExport, actCommitted := .established, gradeThreeRelics := 2 } =
      (.established, some (.minorPlot, ⟨.upToFiveYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt151Para2CulturalRelics.expected
      { actor := .naturalPerson, direction := .outboundExport, actCommitted := .established,
        gradeThreeRelics := 2, severeDamageOrIrrecoverable := true } =
      (.established, some (.basicPlot, ⟨.fiveToTenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt151Para2CulturalRelics.expected
      { actor := .naturalPerson, direction := .outboundExport, actCommitted := .established, gradeThreeRelics := 3 } =
      (.established, some (.basicPlot, ⟨.fiveToTenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt151Para2CulturalRelics.expected
      { actor := .naturalPerson, direction := .outboundExport, actCommitted := .established, gradeThreeRelics := 8 } =
      (.established, some (.basicPlot, ⟨.fiveToTenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt151Para2CulturalRelics.expected
      { actor := .naturalPerson, direction := .outboundExport, actCommitted := .established, gradeThreeRelics := 9 } =
      (.established, some (.aggravatedTopPlot, ⟨.tenYearsOrMoreOrLife, .mandatoryConfiscation, false, false, none⟩)) ∧
    -- 第12条第2款科学价值古脊椎/古人类化石转致
    evaluateArt151Para2CulturalRelics.expected
      { actor := .naturalPerson, direction := .outboundExport, actCommitted := .established,
        scientificVertebrateOrHumanFossilGrade := some 1 } =
      (.established, some (.aggravatedTopPlot, ⟨.tenYearsOrMoreOrLife, .mandatoryConfiscation, false, false, none⟩)) := by
  refine ⟨?_, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  rintro ⟨actor, dir, act, g1, g2, g3, fos, dmg, plot⟩ rfl
  rfl

/-- 《刑法》第151条第2款走私珍贵动物及其制品（联读《法释〔2014〕10号》第9条、第10条）事实输入。 -/
@[legal_model] structure RareWildlifeSmugglingFacts where
  actor : SmugglingActorKind
  direction : BorderDirection
  actCommitted : FactStatus
  isListedOrCitesCaptiveIncluded : FactStatus
  liveAnimalReachesTableTier : Nat := 0
  hasLiveProtectedAnimalBelowTable1 : Bool := false
  wildlifeProductValueFen : Nat := 0
  causedAnimalDeathOrIrrecoverable : Bool := false
  hasSyndicateOrSpecialVehiclePlot : Bool := false
  nonProfitSouvenirPurpose : Bool := false
  manifestlyMinorCircumstances : Bool := false

/-- 《刑法》第151条第2款走私珍贵动物及其制品定罪量刑模型（《法释〔2014〕10号》第9条、第10条）：
返回 `(三值可罚状态, Option (情节档位 × 法定刑 × 是否具备第9条第4款免予刑事处罚资格))`。
完整覆盖进出口双向规制、人工驯养繁殖纳入（第10条第1款）、制品价值 `20,000,000` 分（20万元）与 `100,000,000` 分（100万元）三档阶梯、
造成珍贵动物死亡或无法追回升档，以及第9条第4款“不以牟利为目的，为留作纪念而走私珍贵动物制品进境，数额不满十万元（`10,000,000` 分）”的免罚与显著轻微出罪。 -/
@[legal_model] def evaluateArt151Para2RareWildlife :
    LegalModel (RareWildlifeSmugglingFacts → FactStatus × Option (ContrabandThreeTierSeverity × SmugglingSentenceBand × Bool)) :=
  ⟨{ source := ⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
        "2014-09-10", 9, "1"⟩,
        "走私国家一、二级保护动物未达到本解释附表中（一）规定的数量标准，或者走私珍贵动物制品数额不满二十万元的，可以认定为刑法第一百五十一条第二款规定的“情节较轻”。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 9, "2"⟩,
          "具有下列情形之一的，依照刑法第一百五十一条第二款的规定处五年以上十年以下有期徒刑，并处罚金：\n（一）走私国家一、二级保护动物达到本解释附表中（一）规定的数量标准的；\n（二）走私珍贵动物制品数额在二十万元以上不满一百万元的；\n（三）走私国家一、二级保护动物未达到本解释附表中（一）规定的数量标准，但具有造成该珍贵动物死亡或者无法追回等情节的。"⟩,
        .relatedProvision, "达附表（一）或制品数额20万..100万元，或未达附表（一）但致动物死亡/无法追回的处 60..120 个月并处罚金。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 9, "3"⟩,
          "具有下列情形之一的，应当认定为刑法第一百五十一条第二款规定的“情节特别严重”：\n（一）走私国家一、二级保护动物达到本解释附表中（二）规定的数量标准的；\n（二）走私珍贵动物制品数额在一百万元以上的；\n（三）走私国家一、二级保护动物达到本解释附表中（一）规定的数量标准，且属于犯罪集团的首要分子，使用特种车辆从事走私活动，或者造成该珍贵动物死亡、无法追回等情形的。"⟩,
        .relatedProvision, "达附表（二）或制品数额100万元以上，或达附表（一）且具加重情节的处十年以上或无期并处没收财产。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 9, "4"⟩,
          "不以牟利为目的，为留作纪念而走私珍贵动物制品进境，数额不满十万元的，可以免予刑事处罚；情节显著轻微的，不作为犯罪处理。"⟩,
        .relatedProvision, "非牟利留作纪念走私制品进境且不满10万元（10,000,000分）的可免予刑事处罚，显著轻微不作为犯罪处理。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 10, "1"⟩,
          "刑法第一百五十一条第二款规定的“珍贵动物”，包括列入《国家重点保护野生动物名录》中的国家一、二级保护野生动物，《濒危野生动植物种国际贸易公约》附录Ⅰ、附录Ⅱ中的野生动物，以及驯养繁殖的上述动物。"⟩,
        .relatedProvision, "珍贵动物涵盖国家一二级、CITES附录Ⅰ/Ⅱ及人工驯养繁殖的上述动物。"⟩]
     methods := [.literal, .systematic]
     conclusion := "珍贵动物及其制品进出口双向规制，制品价值以 `2000万分`（20万元）与 `1亿分`（100万元）划分三档，并单独保留进境非牟利纪念品不满 `1000万分`（10万元）的免罚与出罪通道。"
     scopeNote := "第9条第4款仅适用于走私珍贵动物制品进境（不含活体动物走私，亦不含出境走私）。" },
   fun f =>
     match f.actCommitted.and f.isListedOrCitesCaptiveIncluded with
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)
     | .established =>
       let unitFine := f.actor == .unitActor
       let souvenirCarveout :=
         (f.direction == .inboundImport) &&
         (f.actor == .naturalPerson) &&
         f.nonProfitSouvenirPurpose &&
         (f.liveAnimalReachesTableTier == 0) &&
         (!f.hasLiveProtectedAnimalBelowTable1) &&
         decide (1 ≤ f.wildlifeProductValueFen ∧ f.wildlifeProductValueFen < 10_000_000)
       if souvenirCarveout && f.manifestlyMinorCircumstances then
         (.negated, none)
       else
         let rawTop :=
           decide (2 ≤ f.liveAnimalReachesTableTier ∨ 100_000_000 ≤ f.wildlifeProductValueFen) ||
           ((f.liveAnimalReachesTableTier == 1) &&
            (f.hasSyndicateOrSpecialVehiclePlot || f.causedAnimalDeathOrIrrecoverable))
         let rawBasic :=
           (f.liveAnimalReachesTableTier == 1) ||
           decide (20_000_000 ≤ f.wildlifeProductValueFen ∧ f.wildlifeProductValueFen < 100_000_000) ||
           (f.hasLiveProtectedAnimalBelowTable1 && f.causedAnimalDeathOrIrrecoverable)
         let rawMinor :=
           f.hasLiveProtectedAnimalBelowTable1 ||
           decide (1 ≤ f.wildlifeProductValueFen ∧ f.wildlifeProductValueFen < 20_000_000)
         if rawTop then
           (.established,
            some (.aggravatedTopPlot,
                  { custodial := .tenYearsOrMoreOrLife
                    personalProperty := .mandatoryConfiscation
                    unitFineRequired := unitFine },
                  false))
         else if rawBasic then
           (.established,
            some (.basicPlot,
                  { custodial := .fiveToTenYearsFixedTerm
                    personalProperty := .concurrentFine
                    unitFineRequired := unitFine },
                  false))
         else if rawMinor then
           (.established,
            some (.minorPlot,
                  { custodial := .upToFiveYearsFixedTerm
                    personalProperty := .concurrentFine
                    unitFineRequired := unitFine },
                  souvenirCarveout))
         else
           (.negated, none)⟩

/-- 定理 6（第151条第2款珍贵动物制品 `20万 / 100万` 价值阶梯、进出口双向适用与不满 `10万` 进境纪念品免罚/出罪定理）：
核验进出口双向可罚性、`19,999,999 / 20,000,000 / 99,999,999 / 100,000,000` 分三档分界、活体动物死亡升档，
以及非牟利留作纪念进境在 `< 10,000,000` 分（`9,999,999` vs `10,000,000` 分及出境对照）下的免罚资格与显著轻微出罪边界。 -/
theorem art151Para2RareWildlife_valueTableLadder_and_souvenirExemption_iff :
    -- 制品价值 19,999,999（较轻）/ 20,000,000（基本）/ 99,999,999（基本）/ 100,000,000（特别严重），且进境出境均受规制
    evaluateArt151Para2RareWildlife.expected
      { actor := .naturalPerson, direction := .inboundImport, actCommitted := .established,
        isListedOrCitesCaptiveIncluded := .established, wildlifeProductValueFen := 19_999_999 } =
      (.established, some (.minorPlot, ⟨.upToFiveYearsFixedTerm, .concurrentFine, false, false, none⟩, false)) ∧
    evaluateArt151Para2RareWildlife.expected
      { actor := .naturalPerson, direction := .outboundExport, actCommitted := .established,
        isListedOrCitesCaptiveIncluded := .established, wildlifeProductValueFen := 20_000_000 } =
      (.established, some (.basicPlot, ⟨.fiveToTenYearsFixedTerm, .concurrentFine, false, false, none⟩, false)) ∧
    evaluateArt151Para2RareWildlife.expected
      { actor := .naturalPerson, direction := .inboundImport, actCommitted := .established,
        isListedOrCitesCaptiveIncluded := .established, wildlifeProductValueFen := 99_999_999 } =
      (.established, some (.basicPlot, ⟨.fiveToTenYearsFixedTerm, .concurrentFine, false, false, none⟩, false)) ∧
    evaluateArt151Para2RareWildlife.expected
      { actor := .naturalPerson, direction := .inboundImport, actCommitted := .established,
        isListedOrCitesCaptiveIncluded := .established, wildlifeProductValueFen := 100_000_000 } =
      (.established, some (.aggravatedTopPlot, ⟨.tenYearsOrMoreOrLife, .mandatoryConfiscation, false, false, none⟩, false)) ∧
    -- 第9条第4款：进境 + 非牟利纪念 + < 10,000,000 分 -> 显著轻微出罪，否则保留免罚资格；满 10,000,000 分或出境则无该免罚资格
    evaluateArt151Para2RareWildlife.expected
      { actor := .naturalPerson, direction := .inboundImport, actCommitted := .established,
        isListedOrCitesCaptiveIncluded := .established, wildlifeProductValueFen := 1,
        nonProfitSouvenirPurpose := true, manifestlyMinorCircumstances := true } =
      (.negated, none) ∧
    evaluateArt151Para2RareWildlife.expected
      { actor := .naturalPerson, direction := .inboundImport, actCommitted := .established,
        isListedOrCitesCaptiveIncluded := .established, wildlifeProductValueFen := 9_999_999,
        nonProfitSouvenirPurpose := true, manifestlyMinorCircumstances := true } =
      (.negated, none) ∧
    evaluateArt151Para2RareWildlife.expected
      { actor := .naturalPerson, direction := .inboundImport, actCommitted := .established,
        isListedOrCitesCaptiveIncluded := .established, wildlifeProductValueFen := 9_999_999,
        nonProfitSouvenirPurpose := true, manifestlyMinorCircumstances := false } =
      (.established, some (.minorPlot, ⟨.upToFiveYearsFixedTerm, .concurrentFine, false, false, none⟩, true)) ∧
    evaluateArt151Para2RareWildlife.expected
      { actor := .naturalPerson, direction := .inboundImport, actCommitted := .established,
        isListedOrCitesCaptiveIncluded := .established, wildlifeProductValueFen := 10_000_000,
        nonProfitSouvenirPurpose := true, manifestlyMinorCircumstances := true } =
      (.established, some (.minorPlot, ⟨.upToFiveYearsFixedTerm, .concurrentFine, false, false, none⟩, false)) ∧
    evaluateArt151Para2RareWildlife.expected
      { actor := .naturalPerson, direction := .outboundExport, actCommitted := .established,
        isListedOrCitesCaptiveIncluded := .established, wildlifeProductValueFen := 5_000_000,
        nonProfitSouvenirPurpose := true, manifestlyMinorCircumstances := true } =
      (.established, some (.minorPlot, ⟨.upToFiveYearsFixedTerm, .concurrentFine, false, false, none⟩, false)) ∧
    -- 活体动物未达附表（一）致动物死亡升基本档，达附表（一）致死亡升特别严重
    evaluateArt151Para2RareWildlife.expected
      { actor := .naturalPerson, direction := .inboundImport, actCommitted := .established,
        isListedOrCitesCaptiveIncluded := .established, hasLiveProtectedAnimalBelowTable1 := true,
        causedAnimalDeathOrIrrecoverable := true } =
      (.established, some (.basicPlot, ⟨.fiveToTenYearsFixedTerm, .concurrentFine, false, false, none⟩, false)) ∧
    evaluateArt151Para2RareWildlife.expected
      { actor := .naturalPerson, direction := .inboundImport, actCommitted := .established,
        isListedOrCitesCaptiveIncluded := .established, liveAnimalReachesTableTier := 1,
        causedAnimalDeathOrIrrecoverable := true } =
      (.established, some (.aggravatedTopPlot, ⟨.tenYearsOrMoreOrLife, .mandatoryConfiscation, false, false, none⟩, false)) := by
  repeat' (first | rfl | constructor)

/-- 《刑法》第151条第3款与第152条第2款共用的两阶情节等级（基本入罪档 vs 加重升档）。 -/
@[legal_model, legal_non_action] inductive ContrabandTwoTierSeverity where
  | entryTier
  | aggravatedTier
  deriving DecidableEq, Repr

@[legal_model] def contrabandTwoTierSeverities :
    LegalModel (List ContrabandTwoTierSeverity) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 151 "3"
        "走私珍稀植物及其制品等国家禁止进出口的其他货物、物品的，处五年以下有期徒刑或者拘役，并处或者单处罚金；情节严重的，处五年以上有期徒刑，并处罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 152 "2"
          "逃避海关监管将境外固体废物、液态废物和气态废物运输进境，情节严重的，处五年以下有期徒刑，并处或者单处罚金；情节特别严重的，处五年以上有期徒刑，并处罚金。",
        .relatedProvision, "第152条第2款同样采用“五年以下并处或单处罚金 -> 五年以上并处罚金”两档无无期徒刑结构。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第151条第3款与第152条第2款均实行 `0..60` 个月（并处或者单处罚金）与 `60..180` 个月（并处罚金）两阶结构，最高刑封顶十五年有期徒刑。"
     scopeNote := "第152条第2款以“情节严重”为第一入罪档、“情节特别严重”为第二升档。" },
   [.entryTier, .aggravatedTier]⟩

@[legal_model] def contrabandTwoTierSeverityTerms :
    LegalModel.EnumerationMapping contrabandTwoTierSeverities :=
  contrabandTwoTierSeverities.mapAtoms [
    ("处五年以下有期徒刑或者拘役", .entryTier),
    ("情节严重的，处五年以上", .aggravatedTier)]

/-- 《刑法》第151条第3款走私国家禁止进出口的货物、物品（《法释〔2014〕10号》第11条第1款第1至7项、第2款）事实输入。 -/
@[legal_model] structure ProhibitedGoodsArt151Para3Facts where
  actor : SmugglingActorKind
  actCommitted : FactStatus
  gradeOneRarePlants : Nat := 0
  gradeTwoRarePlants : Nat := 0
  rarePlantOrProductValueFen : Nat := 0
  keyOrUnnamedPaleoFossils : Nat := 0
  generalPaleoFossils : Nat := 0
  prohibitedToxicTons : Nat := 0
  prohibitedToxicValueFen : Nat := 0
  epidemicZoneCargoTons : Nat := 0
  epidemicZoneCargoValueFen : Nat := 0
  charcoalSilicaResourceTons : Nat := 0
  charcoalSilicaResourceValueFen : Nat := 0
  usedVehiclesMachineryOrOtherTons : Nat := 0
  usedVehiclesMachineryOrOtherValueFen : Nat := 0
  hasSubThresholdProhibitedItem : Bool := false
  hasSyndicateVehiclePollutionOrClassAPlaguePlot : Bool := false

/-- 《刑法》第151条第3款走私珍稀植物等国家禁止进出口的其他货物、物品定罪量刑模型（《法释〔2014〕10号》第11条、第12条第1款）：
完整覆盖第11条第1款全部六类量化标准及其精确五倍升档阈值（一级植物 `5/25` 株、二级植物 `10/50` 株或 `20万/100万` 元；
重点/未命名古生物化石 `1..9/≥10` 件、一般古生物化石 `10/50` 件；禁止进出口有毒物质 `1/5` 吨或 `2万/10万` 元；
境外疫区动植物及其产品 `5/25` 吨或 `5万/25万` 元；木炭硅砂等 `10/50` 吨或 `10万/50万` 元；旧机动车切割车旧机电等 `20/100` 吨或 `20万/100万` 元）
以及第7项严重污染环境/引起甲类传染病传播或重大动植物疫情的补足入罪与升档。 -/
@[legal_model] def evaluateArt151Para3ProhibitedGoods :
    LegalModel (ProhibitedGoodsArt151Para3Facts → FactStatus × Option (ContrabandTwoTierSeverity × SmugglingSentenceBand)) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 151 "3"
        "走私珍稀植物及其制品等国家禁止进出口的其他货物、物品的，处五年以下有期徒刑或者拘役，并处或者单处罚金；情节严重的，处五年以上有期徒刑，并处罚金。"
     supporting := [
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 11, "1"⟩,
          "走私国家禁止进出口的货物、物品，具有下列情形之一的，依照刑法第一百五十一条第三款的规定处五年以下有期徒刑或者拘役，并处或者单处罚金：\n（一）走私国家一级保护野生植物五株以上不满二十五株，国家二级保护野生植物十株以上不满五十株，或者珍稀植物、珍稀植物制品数额在二十万元以上不满一百万元的；\n（二）走私重点保护古生物化石或者未命名的古生物化石不满十件，或者一般保护古生物化石十件以上不满五十件的；\n（三）走私禁止进出口的有毒物质一吨以上不满五吨，或者数额在二万元以上不满十万元的；\n（四）走私来自境外疫区的动植物及其产品五吨以上不满二十五吨，或者数额在五万元以上不满二十五万元的；\n（五）走私木炭、硅砂等妨害环境、资源保护的货物、物品十吨以上不满五十吨，或者数额在十万元以上不满五十万元的；\n（六）走私旧机动车、切割车、旧机电产品或者其他禁止进出口的货物、物品二十吨以上不满一百吨，或者数额在二十万元以上不满一百万元的；\n（七）数量或者数额未达到本款第一项至第六项规定的标准，但属于犯罪集团的首要分子，使用特种车辆从事走私活动，造成环境严重污染，或者引起甲类传染病传播、重大动植物疫情等情形的。"⟩,
        .authoritativeInterpretation, "《法释〔2014〕10号》第11条第1款界定第151条第3款七项基础入罪门槛。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 11, "2"⟩,
          "具有下列情形之一的，应当认定为刑法第一百五十一条第三款规定的“情节严重”：\n（一）走私数量或者数额超过前款第一项至第六项规定的标准的；\n（二）达到前款第一项至第六项规定的标准，且属于犯罪集团的首要分子，使用特种车辆从事走私活动，造成环境严重污染，或者引起甲类传染病传播、重大动植物疫情等情形的。"⟩,
        .authoritativeInterpretation, "《法释〔2014〕10号》第11条第2款界定第151条第3款“情节严重”（60..180个月+并处罚金）五倍升档及情节叠加升档标准。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第151条第3款六类标的全线遵循 `1 : 5` 比例划分 `0..60` 个月（并处或者单处罚金）与 `60..180` 个月（并处罚金）两档，并由四类严重危害情节提供未达标入罪与达标升档。"
     scopeNote := "珍稀植物依第12条第1款包含人工培育的国家一二级保护野生植物及CITES附录Ⅰ/Ⅱ植物。" },
   fun f =>
     match f.actCommitted with
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)
     | .established =>
       let unitFine := f.actor == .unitActor
       let reachesAggravatedQty :=
         decide (25 ≤ f.gradeOneRarePlants ∨ 50 ≤ f.gradeTwoRarePlants ∨
                 100_000_000 ≤ f.rarePlantOrProductValueFen ∨
                 10 ≤ f.keyOrUnnamedPaleoFossils ∨ 50 ≤ f.generalPaleoFossils ∨
                 5 ≤ f.prohibitedToxicTons ∨ 10_000_000 ≤ f.prohibitedToxicValueFen ∨
                 25 ≤ f.epidemicZoneCargoTons ∨ 25_000_000 ≤ f.epidemicZoneCargoValueFen ∨
                 50 ≤ f.charcoalSilicaResourceTons ∨ 50_000_000 ≤ f.charcoalSilicaResourceValueFen ∨
                 100 ≤ f.usedVehiclesMachineryOrOtherTons ∨
                 100_000_000 ≤ f.usedVehiclesMachineryOrOtherValueFen)
       let reachesEntryQty :=
         decide ((5 ≤ f.gradeOneRarePlants ∧ f.gradeOneRarePlants < 25) ∨
                 (10 ≤ f.gradeTwoRarePlants ∧ f.gradeTwoRarePlants < 50) ∨
                 (20_000_000 ≤ f.rarePlantOrProductValueFen ∧ f.rarePlantOrProductValueFen < 100_000_000) ∨
                 (1 ≤ f.keyOrUnnamedPaleoFossils ∧ f.keyOrUnnamedPaleoFossils < 10) ∨
                 (10 ≤ f.generalPaleoFossils ∧ f.generalPaleoFossils < 50) ∨
                 (1 ≤ f.prohibitedToxicTons ∧ f.prohibitedToxicTons < 5) ∨
                 (2_000_000 ≤ f.prohibitedToxicValueFen ∧ f.prohibitedToxicValueFen < 10_000_000) ∨
                 (5 ≤ f.epidemicZoneCargoTons ∧ f.epidemicZoneCargoTons < 25) ∨
                 (5_000_000 ≤ f.epidemicZoneCargoValueFen ∧ f.epidemicZoneCargoValueFen < 25_000_000) ∨
                 (10 ≤ f.charcoalSilicaResourceTons ∧ f.charcoalSilicaResourceTons < 50) ∨
                 (10_000_000 ≤ f.charcoalSilicaResourceValueFen ∧ f.charcoalSilicaResourceValueFen < 50_000_000) ∨
                 (20 ≤ f.usedVehiclesMachineryOrOtherTons ∧ f.usedVehiclesMachineryOrOtherTons < 100) ∨
                 (20_000_000 ≤ f.usedVehiclesMachineryOrOtherValueFen ∧
                  f.usedVehiclesMachineryOrOtherValueFen < 100_000_000))
       if reachesAggravatedQty || (reachesEntryQty && f.hasSyndicateVehiclePollutionOrClassAPlaguePlot) then
         (.established,
          some (.aggravatedTier,
                { custodial := .fiveToFifteenYearsFixedTerm
                  personalProperty := .concurrentFine
                  unitFineRequired := unitFine }))
       else if reachesEntryQty || (f.hasSubThresholdProhibitedItem && f.hasSyndicateVehiclePollutionOrClassAPlaguePlot) then
         (.established,
          some (.entryTier,
                { custodial := .upToFiveYearsOrDetention
                  personalProperty := .concurrentOrStandaloneFine
                  unitFineRequired := unitFine }))
       else
         (.negated, none)⟩

/-- 定理 7（第151条第3款禁止进出口货物物品六类标的五倍比例阶梯与疫情/污染升档定理）：
逐项核验一级/二级珍稀植物（`5/25`、`10/50`、`20万/100万`）、古生物化石（`1/10`、`10/50`）、有毒物质（`1/5`吨、`2万/10万`）、
疫区动植物（`5/25`吨、`5万/25万`）、木炭硅砂（`10/50`吨、`10万/50万`）、旧机动车旧机电（`20/100`吨、`20万/100万`）及甲类传染病/严重污染情节。 -/
theorem art151Para3ProhibitedGoods_sixProngFivefoldLadder_iff :
    evaluateArt151Para3ProhibitedGoods.expected
      { actor := .naturalPerson, actCommitted := .established, gradeOneRarePlants := 4,
        gradeTwoRarePlants := 9, rarePlantOrProductValueFen := 19_999_999 } =
      (.negated, none) ∧
    evaluateArt151Para3ProhibitedGoods.expected
      { actor := .naturalPerson, actCommitted := .established, gradeOneRarePlants := 5 } =
      (.established, some (.entryTier, ⟨.upToFiveYearsOrDetention, .concurrentOrStandaloneFine, false, false, none⟩)) ∧
    evaluateArt151Para3ProhibitedGoods.expected
      { actor := .naturalPerson, actCommitted := .established, gradeOneRarePlants := 25 } =
      (.established, some (.aggravatedTier, ⟨.fiveToFifteenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt151Para3ProhibitedGoods.expected
      { actor := .naturalPerson, actCommitted := .established, gradeTwoRarePlants := 10 } =
      (.established, some (.entryTier, ⟨.upToFiveYearsOrDetention, .concurrentOrStandaloneFine, false, false, none⟩)) ∧
    evaluateArt151Para3ProhibitedGoods.expected
      { actor := .naturalPerson, actCommitted := .established, gradeTwoRarePlants := 50 } =
      (.established, some (.aggravatedTier, ⟨.fiveToFifteenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt151Para3ProhibitedGoods.expected
      { actor := .naturalPerson, actCommitted := .established, keyOrUnnamedPaleoFossils := 1 } =
      (.established, some (.entryTier, ⟨.upToFiveYearsOrDetention, .concurrentOrStandaloneFine, false, false, none⟩)) ∧
    evaluateArt151Para3ProhibitedGoods.expected
      { actor := .naturalPerson, actCommitted := .established, keyOrUnnamedPaleoFossils := 10 } =
      (.established, some (.aggravatedTier, ⟨.fiveToFifteenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt151Para3ProhibitedGoods.expected
      { actor := .naturalPerson, actCommitted := .established, generalPaleoFossils := 10 } =
      (.established, some (.entryTier, ⟨.upToFiveYearsOrDetention, .concurrentOrStandaloneFine, false, false, none⟩)) ∧
    evaluateArt151Para3ProhibitedGoods.expected
      { actor := .naturalPerson, actCommitted := .established, generalPaleoFossils := 50 } =
      (.established, some (.aggravatedTier, ⟨.fiveToFifteenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt151Para3ProhibitedGoods.expected
      { actor := .naturalPerson, actCommitted := .established, prohibitedToxicTons := 1 } =
      (.established, some (.entryTier, ⟨.upToFiveYearsOrDetention, .concurrentOrStandaloneFine, false, false, none⟩)) ∧
    evaluateArt151Para3ProhibitedGoods.expected
      { actor := .naturalPerson, actCommitted := .established, prohibitedToxicValueFen := 10_000_000 } =
      (.established, some (.aggravatedTier, ⟨.fiveToFifteenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt151Para3ProhibitedGoods.expected
      { actor := .naturalPerson, actCommitted := .established, epidemicZoneCargoTons := 5 } =
      (.established, some (.entryTier, ⟨.upToFiveYearsOrDetention, .concurrentOrStandaloneFine, false, false, none⟩)) ∧
    evaluateArt151Para3ProhibitedGoods.expected
      { actor := .naturalPerson, actCommitted := .established, epidemicZoneCargoValueFen := 25_000_000 } =
      (.established, some (.aggravatedTier, ⟨.fiveToFifteenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt151Para3ProhibitedGoods.expected
      { actor := .naturalPerson, actCommitted := .established, charcoalSilicaResourceTons := 10 } =
      (.established, some (.entryTier, ⟨.upToFiveYearsOrDetention, .concurrentOrStandaloneFine, false, false, none⟩)) ∧
    evaluateArt151Para3ProhibitedGoods.expected
      { actor := .naturalPerson, actCommitted := .established, charcoalSilicaResourceValueFen := 50_000_000 } =
      (.established, some (.aggravatedTier, ⟨.fiveToFifteenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt151Para3ProhibitedGoods.expected
      { actor := .naturalPerson, actCommitted := .established, usedVehiclesMachineryOrOtherTons := 20 } =
      (.established, some (.entryTier, ⟨.upToFiveYearsOrDetention, .concurrentOrStandaloneFine, false, false, none⟩)) ∧
    evaluateArt151Para3ProhibitedGoods.expected
      { actor := .naturalPerson, actCommitted := .established, usedVehiclesMachineryOrOtherValueFen := 100_000_000 } =
      (.established, some (.aggravatedTier, ⟨.fiveToFifteenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt151Para3ProhibitedGoods.expected
      { actor := .naturalPerson, actCommitted := .established, hasSubThresholdProhibitedItem := true,
        hasSyndicateVehiclePollutionOrClassAPlaguePlot := true } =
      (.established, some (.entryTier, ⟨.upToFiveYearsOrDetention, .concurrentOrStandaloneFine, false, false, none⟩)) ∧
    evaluateArt151Para3ProhibitedGoods.expected
      { actor := .naturalPerson, actCommitted := .established, gradeOneRarePlants := 5,
        hasSyndicateVehiclePollutionOrClassAPlaguePlot := true } =
      (.established, some (.aggravatedTier, ⟨.fiveToFifteenYearsFixedTerm, .concurrentFine, false, false, none⟩)) := by
  repeat' (first | rfl | constructor)

/-- 《刑法》第152条第1款走私淫秽物品罪（联读《法释〔2014〕10号》第13条）事实输入。 -/
@[legal_model] structure ObsceneArticlesSmugglingFacts where
  actor : SmugglingActorKind
  actCommitted : FactStatus
  forProfitOrDisseminationPurpose : FactStatus
  videoTapesOrDiscs : Nat := 0
  audioTapesOrDiscs : Nat := 0
  playingCardsBooksOrAlbums : Nat := 0
  photosOrPictures : Nat := 0
  hasSyndicateOrSpecialVehiclePlot : Bool := false

/-- 《刑法》第152条第1款走私淫秽物品罪定罪量刑模型（《法释〔2014〕10号》第13条）：
强制核验“以牟利或者传播为目的”主观目的门槛（个人自用无传播无牟利目的不构成本罪），并按录像影碟 `50/100/500`、录音音碟 `100/200/1000`、
扑克书刊画册 `100/200/1000`、照片画片 `500/1000/5000` 配置 `0..36` 个月、`36..120` 个月、`≥ 120` 个月或无期三档法定刑。 -/
@[legal_model] def evaluateArt152Para1ObsceneArticles :
    LegalModel (ObsceneArticlesSmugglingFacts → FactStatus × Option (ContrabandThreeTierSeverity × SmugglingSentenceBand)) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 152 "1"
        "以牟利或者传播为目的，走私淫秽的影片、录像带、录音带、图片、书刊或者其他淫秽物品的，处三年以上十年以下有期徒刑，并处罚金；情节严重的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产；情节较轻的，处三年以下有期徒刑、拘役或者管制，并处罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 152 "3"
          "单位犯前两款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照前两款的规定处罚。",
        .relatedProvision, "单位犯第152条前两款罪实行同标双罚。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 13, "1"⟩,
          "以牟利或者传播为目的，走私淫秽物品，达到下列数量之一的，可以认定为刑法第一百五十二条第一款规定的“情节较轻”：\n（一）走私淫秽录像带、影碟五十盘（张）以上不满一百盘（张）的；\n（二）走私淫秽录音带、音碟一百盘（张）以上不满二百盘（张）的；\n（三）走私淫秽扑克、书刊、画册一百副（册）以上不满二百副（册）的；\n（四）走私淫秽照片、画片五百张以上不满一千张的；\n（五）走私其他淫秽物品相当于上述数量的。"⟩,
        .authoritativeInterpretation, "第13条第1款界定走私淫秽物品“情节较轻”（0..36个月+并处罚金）数量门槛。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 13, "2"⟩,
          "走私淫秽物品在前款规定的最高数量以上不满最高数量五倍的，依照刑法第一百五十二条第一款的规定处三年以上十年以下有期徒刑，并处罚金。"⟩,
        .authoritativeInterpretation, "第13条第2款界定基本档（36..120个月+并处罚金）为较轻档最高数量以上不满五倍。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 13, "3"⟩,
          "走私淫秽物品在第一款规定的最高数量五倍以上，或者在第一款规定的最高数量以上不满五倍，但属于犯罪集团的首要分子，使用特种车辆从事走私活动等情形的，应当认定为刑法第一百五十二条第一款规定的“情节严重”。"⟩,
        .authoritativeInterpretation, "第13条第3款界定“情节严重”（120个月以上或无期+罚金或没收财产）为五倍以上或基本档叠加集团首要分子/特种车辆。"⟩]
     methods := [.literal, .systematic]
     conclusion := "走私淫秽物品罪以牟利或传播目的为必要构成要件，四类载体按较轻上限及其五倍划分三档法定刑。"
     scopeNote := "无牟利亦无传播目的携带少量自用淫秽物品进出境属海关行政查处范畴，不构成本罪。" },
   fun f =>
     match f.actCommitted.and f.forProfitOrDisseminationPurpose with
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)
     | .established =>
       let unitFine := f.actor == .unitActor
       let reachesSeriousQty :=
         decide (500 ≤ f.videoTapesOrDiscs ∨ 1_000 ≤ f.audioTapesOrDiscs ∨
                 1_000 ≤ f.playingCardsBooksOrAlbums ∨ 5_000 ≤ f.photosOrPictures)
       let reachesBasicQty :=
         decide ((100 ≤ f.videoTapesOrDiscs ∧ f.videoTapesOrDiscs < 500) ∨
                 (200 ≤ f.audioTapesOrDiscs ∧ f.audioTapesOrDiscs < 1_000) ∨
                 (200 ≤ f.playingCardsBooksOrAlbums ∧ f.playingCardsBooksOrAlbums < 1_000) ∨
                 (1_000 ≤ f.photosOrPictures ∧ f.photosOrPictures < 5_000))
       let reachesMinorQty :=
         decide ((50 ≤ f.videoTapesOrDiscs ∧ f.videoTapesOrDiscs < 100) ∨
                 (100 ≤ f.audioTapesOrDiscs ∧ f.audioTapesOrDiscs < 200) ∨
                 (100 ≤ f.playingCardsBooksOrAlbums ∧ f.playingCardsBooksOrAlbums < 200) ∨
                 (500 ≤ f.photosOrPictures ∧ f.photosOrPictures < 1_000))
       if reachesSeriousQty || (reachesBasicQty && f.hasSyndicateOrSpecialVehiclePlot) then
         (.established,
          some (.aggravatedTopPlot,
                { custodial := .tenYearsOrMoreOrLife
                  personalProperty := .concurrentFineOrConfiscation
                  unitFineRequired := unitFine }))
       else if reachesBasicQty then
         (.established,
          some (.basicPlot,
                { custodial := .threeToTenYearsFixedTerm
                  personalProperty := .concurrentFine
                  unitFineRequired := unitFine }))
       else if reachesMinorQty then
         (.established,
          some (.minorPlot,
                { custodial := .upToThreeYearsDetentionOrSurveillance
                  personalProperty := .concurrentFine
                  unitFineRequired := unitFine }))
       else
         (.negated, none)⟩

/-- 定理 8（第152条第1款走私淫秽物品牟利/传播目的门槛与四类载体五倍阶梯充要定理）：
证明缺乏牟利或传播目的时即便数量极大亦不构成本罪，并在确立目的时精确验证四类载体在较轻、基本与严重三档的临界阈值。 -/
theorem art152Para1ObsceneArticles_purposeGate_and_fivefoldLadder_iff :
    (∀ f : ObsceneArticlesSmugglingFacts,
      f.forProfitOrDisseminationPurpose = .negated →
        evaluateArt152Para1ObsceneArticles.expected f = (.negated, none)) ∧
    evaluateArt152Para1ObsceneArticles.expected
      { actor := .naturalPerson, actCommitted := .established,
        forProfitOrDisseminationPurpose := .negated, videoTapesOrDiscs := 10_000 } =
      (.negated, none) ∧
    evaluateArt152Para1ObsceneArticles.expected
      { actor := .naturalPerson, actCommitted := .established,
        forProfitOrDisseminationPurpose := .established,
        videoTapesOrDiscs := 49, audioTapesOrDiscs := 99,
        playingCardsBooksOrAlbums := 99, photosOrPictures := 499 } =
      (.negated, none) ∧
    evaluateArt152Para1ObsceneArticles.expected
      { actor := .naturalPerson, actCommitted := .established,
        forProfitOrDisseminationPurpose := .established, videoTapesOrDiscs := 50 } =
      (.established, some (.minorPlot, ⟨.upToThreeYearsDetentionOrSurveillance, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt152Para1ObsceneArticles.expected
      { actor := .naturalPerson, actCommitted := .established,
        forProfitOrDisseminationPurpose := .established, videoTapesOrDiscs := 100 } =
      (.established, some (.basicPlot, ⟨.threeToTenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt152Para1ObsceneArticles.expected
      { actor := .naturalPerson, actCommitted := .established,
        forProfitOrDisseminationPurpose := .established, videoTapesOrDiscs := 500 } =
      (.established, some (.aggravatedTopPlot, ⟨.tenYearsOrMoreOrLife, .concurrentFineOrConfiscation, false, false, none⟩)) ∧
    evaluateArt152Para1ObsceneArticles.expected
      { actor := .naturalPerson, actCommitted := .established,
        forProfitOrDisseminationPurpose := .established, audioTapesOrDiscs := 200,
        hasSyndicateOrSpecialVehiclePlot := true } =
      (.established, some (.aggravatedTopPlot, ⟨.tenYearsOrMoreOrLife, .concurrentFineOrConfiscation, false, false, none⟩)) ∧
    evaluateArt152Para1ObsceneArticles.expected
      { actor := .naturalPerson, actCommitted := .established,
        forProfitOrDisseminationPurpose := .established, playingCardsBooksOrAlbums := 1_000 } =
      (.established, some (.aggravatedTopPlot, ⟨.tenYearsOrMoreOrLife, .concurrentFineOrConfiscation, false, false, none⟩)) ∧
    evaluateArt152Para1ObsceneArticles.expected
      { actor := .naturalPerson, actCommitted := .established,
        forProfitOrDisseminationPurpose := .established, photosOrPictures := 5_000 } =
      (.established, some (.aggravatedTopPlot, ⟨.tenYearsOrMoreOrLife, .concurrentFineOrConfiscation, false, false, none⟩)) := by
  refine ⟨?_, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  rintro ⟨actor, act, purp, vid, aud, bk, ph, plot⟩ rfl
  cases act <;> rfl

/-- 《刑法》第152条第2款走私废物罪（联读《法释〔2014〕10号》第14条、第15条）事实输入。 -/
@[legal_model] structure WasteSmugglingFacts where
  actor : SmugglingActorKind
  direction : BorderDirection
  evadedCustomsTransportCommitted : FactStatus
  prohibitedHazardousWasteTons : Nat := 0
  prohibitedNonHazardousWasteTons : Nat := 0
  restrictedRawMaterialWasteTons : Nat := 0
  hasSubThresholdWaste : Bool := false
  hasSyndicateVehicleOrSeverePollutionPlot : Bool := false
  severePollutionWithEspeciallySeriousConsequences : Bool := false

/-- 《刑法》第152条第2款走私废物罪定罪量刑模型（《法释〔2014〕10号》第14条、第15条）：
严格核验境外废物“运输进境”方向门槛，按危险性禁止进口废物 `1/5` 吨、非危险性禁止进口废物 `5/25` 吨、限制进口可用作原料废物 `20/100` 吨
（含容器装气态废物参照执行）配置 `0..60` 个月（并处或者单处罚金）与 `60..180` 个月（并处罚金）两档，并忠实编码第14条第2款第3项
“未达到前款规定的标准，但造成环境严重污染且后果特别严重的”跨过第一档直接升入 `60..180` 个月的跨档跃升规则。 -/
@[legal_model] def evaluateArt152Para2Waste :
    LegalModel (WasteSmugglingFacts → FactStatus × Option (ContrabandTwoTierSeverity × SmugglingSentenceBand)) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 152 "2"
        "逃避海关监管将境外固体废物、液态废物和气态废物运输进境，情节严重的，处五年以下有期徒刑，并处或者单处罚金；情节特别严重的，处五年以上有期徒刑，并处罚金。"
     supporting := [
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 14, "1"⟩,
          "走私国家禁止进口的废物或者国家限制进口的可用作原料的废物，具有下列情形之一的，应当认定为刑法第一百五十二条第二款规定的“情节严重”：\n（一）走私国家禁止进口的危险性固体废物、液态废物分别或者合计达到一吨以上不满五吨的；\n（二）走私国家禁止进口的非危险性固体废物、液态废物分别或者合计达到五吨以上不满二十五吨的；\n（三）走私国家限制进口的可用作原料的固体废物、液态废物分别或者合计达到二十吨以上不满一百吨的；\n（四）未达到上述数量标准，但属于犯罪集团的首要分子，使用特种车辆从事走私活动，或者造成环境严重污染等情形的。"⟩,
        .authoritativeInterpretation, "第14条第1款界定走私废物罪入罪档“情节严重”（0..60个月+并处或单处罚金）吨位与情节标准。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 14, "2"⟩,
          "具有下列情形之一的，应当认定为刑法第一百五十二条第二款规定的“情节特别严重”：\n（一）走私数量超过前款规定的标准的；\n（二）达到前款规定的标准，且属于犯罪集团的首要分子，使用特种车辆从事走私活动，或者造成环境严重污染等情形的；\n（三）未达到前款规定的标准，但造成环境严重污染且后果特别严重的。"⟩,
        .authoritativeInterpretation, "第14条第2款界定“情节特别严重”（60..180个月+并处罚金），含未达吨位标准但造成严重污染且后果特别严重的跨档直升规则。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 14, "3"⟩,
          "走私置于容器中的气态废物，构成犯罪的，参照前两款规定的标准处罚。"⟩,
        .authoritativeInterpretation, "置于容器中的气态废物参照固液态废物吨位与污染标准执行。"⟩]
     methods := [.literal, .systematic]
     conclusion := "走私废物罪仅限境外废物运输进境，三类废物按 `1/5`、`5/25`、`20/100` 吨划分 `0..60` 个月与 `60..180` 个月两档，严重污染且后果特别严重者不受吨位限制直入第二档。"
     scopeNote := "最高刑为十五年有期徒刑（180个月）并处罚金，不设无期徒刑或没收财产。" },
   fun f =>
     if f.direction == .outboundExport then
       (.negated, none)
     else
       match f.evadedCustomsTransportCommitted with
       | .negated => (.negated, none)
       | .undetermined => (.undetermined, none)
       | .established =>
         let unitFine := f.actor == .unitActor
         let reachesTopTons :=
           decide (5 ≤ f.prohibitedHazardousWasteTons ∨
                   25 ≤ f.prohibitedNonHazardousWasteTons ∨
                   100 ≤ f.restrictedRawMaterialWasteTons)
         let reachesEntryTons :=
           decide ((1 ≤ f.prohibitedHazardousWasteTons ∧ f.prohibitedHazardousWasteTons < 5) ∨
                   (5 ≤ f.prohibitedNonHazardousWasteTons ∧ f.prohibitedNonHazardousWasteTons < 25) ∨
                   (20 ≤ f.restrictedRawMaterialWasteTons ∧ f.restrictedRawMaterialWasteTons < 100))
         let anyWastePresent :=
           reachesTopTons || reachesEntryTons || f.hasSubThresholdWaste
         if reachesTopTons ||
            (reachesEntryTons && f.hasSyndicateVehicleOrSeverePollutionPlot) ||
            (anyWastePresent && f.severePollutionWithEspeciallySeriousConsequences) then
           (.established,
            some (.aggravatedTier,
                  { custodial := .fiveToFifteenYearsFixedTerm
                    personalProperty := .concurrentFine
                    unitFineRequired := unitFine }))
         else if reachesEntryTons || (f.hasSubThresholdWaste && f.hasSyndicateVehicleOrSeverePollutionPlot) then
           (.established,
            some (.entryTier,
                  { custodial := .upToFiveYearsFixedTerm
                    personalProperty := .concurrentOrStandaloneFine
                    unitFineRequired := unitFine }))
         else
           (.negated, none)⟩

/-- 定理 9（第152条第2款走私废物进境限定、三类吨位五倍阶梯、严重污染跨档直升及与第152条第1款法定刑对比定理）：
证明：(1) 出境方向不构成第152条第2款走私废物罪；(2) 进境三类废物精确遵循 `1/5`、`5/25`、`20/100` 吨阶梯；
(3) 未达吨位标准但造成环境严重污染且后果特别严重（第14条第2款第3项）直接跃升 `60..180` 个月；
(4) 与第152条第1款淫秽物品最高可处无期徒刑+没收财产不同，第152条第2款最高封顶 `180` 个月且仅处并处罚金。 -/
theorem art152Para2SmugglingWaste_inboundTonnage_and_pollutionJump_iff :
    (∀ f : WasteSmugglingFacts,
      f.direction = .outboundExport →
        evaluateArt152Para2Waste.expected f = (.negated, none)) ∧
    evaluateArt152Para2Waste.expected
      { actor := .naturalPerson, direction := .inboundImport,
        evadedCustomsTransportCommitted := .established,
        prohibitedHazardousWasteTons := 0, prohibitedNonHazardousWasteTons := 4,
        restrictedRawMaterialWasteTons := 19 } =
      (.negated, none) ∧
    evaluateArt152Para2Waste.expected
      { actor := .naturalPerson, direction := .inboundImport,
        evadedCustomsTransportCommitted := .established, prohibitedHazardousWasteTons := 1 } =
      (.established, some (.entryTier, ⟨.upToFiveYearsFixedTerm, .concurrentOrStandaloneFine, false, false, none⟩)) ∧
    evaluateArt152Para2Waste.expected
      { actor := .naturalPerson, direction := .inboundImport,
        evadedCustomsTransportCommitted := .established, prohibitedHazardousWasteTons := 5 } =
      (.established, some (.aggravatedTier, ⟨.fiveToFifteenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt152Para2Waste.expected
      { actor := .naturalPerson, direction := .inboundImport,
        evadedCustomsTransportCommitted := .established, prohibitedNonHazardousWasteTons := 5 } =
      (.established, some (.entryTier, ⟨.upToFiveYearsFixedTerm, .concurrentOrStandaloneFine, false, false, none⟩)) ∧
    evaluateArt152Para2Waste.expected
      { actor := .naturalPerson, direction := .inboundImport,
        evadedCustomsTransportCommitted := .established, prohibitedNonHazardousWasteTons := 25 } =
      (.established, some (.aggravatedTier, ⟨.fiveToFifteenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    evaluateArt152Para2Waste.expected
      { actor := .naturalPerson, direction := .inboundImport,
        evadedCustomsTransportCommitted := .established, restrictedRawMaterialWasteTons := 20 } =
      (.established, some (.entryTier, ⟨.upToFiveYearsFixedTerm, .concurrentOrStandaloneFine, false, false, none⟩)) ∧
    evaluateArt152Para2Waste.expected
      { actor := .naturalPerson, direction := .inboundImport,
        evadedCustomsTransportCommitted := .established, restrictedRawMaterialWasteTons := 100 } =
      (.established, some (.aggravatedTier, ⟨.fiveToFifteenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    -- 第14条第2款第3项：未达吨位标准但造成环境严重污染且后果特别严重 -> 跨过第一档直入 60..180 个月
    evaluateArt152Para2Waste.expected
      { actor := .naturalPerson, direction := .inboundImport,
        evadedCustomsTransportCommitted := .established, hasSubThresholdWaste := true,
        severePollutionWithEspeciallySeriousConsequences := true } =
      (.established, some (.aggravatedTier, ⟨.fiveToFifteenYearsFixedTerm, .concurrentFine, false, false, none⟩)) ∧
    smugglingAllowsLife.expected .fiveToFifteenYearsFixedTerm = false ∧
    smugglingAllowsLife.expected .tenYearsOrMoreOrLife = true := by
  refine ⟨?_, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  rintro ⟨actor, dir, act, haz, nhaz, raw, sub, plot, esp⟩ rfl
  rfl

private theorem unitBandShift_threeWay {Sev : Type}
    (c1 c2 c3 : Bool)
    (s1 s2 s3 : Sev)
    (t1 t2 t3 : SmugglingCustodialTier)
    (p1 p2 p3 : SmugglingPropertyPenalty) :
    let eval (u : Bool) : FactStatus × Option (Sev × SmugglingSentenceBand) :=
      if c1 then (.established, some (s1, { custodial := t1, personalProperty := p1, unitFineRequired := u }))
      else if c2 then (.established, some (s2, { custodial := t2, personalProperty := p2, unitFineRequired := u }))
      else if c3 then (.established, some (s3, { custodial := t3, personalProperty := p3, unitFineRequired := u }))
      else (.negated, none)
    (eval true).1 = (eval false).1 ∧
    (∀ sev band, eval false = (.established, some (sev, band)) →
      eval true = (.established, some (sev, { band with unitFineRequired := true }))) := by
  cases c1 <;> cases c2 <;> cases c3
  all_goals
    refine ⟨rfl, ?_⟩
    intro sev band h
    cases h <;> rfl

private theorem unitBandShift_twoWay {Sev : Type}
    (c1 c2 : Bool)
    (s1 s2 : Sev)
    (t1 t2 : SmugglingCustodialTier)
    (p1 p2 : SmugglingPropertyPenalty) :
    let eval (u : Bool) : FactStatus × Option (Sev × SmugglingSentenceBand) :=
      if c1 then (.established, some (s1, { custodial := t1, personalProperty := p1, unitFineRequired := u }))
      else if c2 then (.established, some (s2, { custodial := t2, personalProperty := p2, unitFineRequired := u }))
      else (.negated, none)
    (eval true).1 = (eval false).1 ∧
    (∀ sev band, eval false = (.established, some (sev, band)) →
      eval true = (.established, some (sev, { band with unitFineRequired := true }))) := by
  cases c1 <;> cases c2
  all_goals
    refine ⟨rfl, ?_⟩
    intro sev band h
    cases h <;> rfl

/-- 定理 10（第151条第4款与第152条第3款联读《法释〔2014〕10号》第24条第1款：违禁品走私单位与自然人同标双罚对称定理）：
对于第151条与第152条全部违禁品及废物走私罪，将主体由自然人切换为单位时：
(1) 入罪与升档真值及情节档位 100% 保持不变（`1 : 1` 同标）；
(2) 单位直接责任人员的主刑档位（含无期徒刑）与个人附加财产刑（含个人罚金或没收财产）完全不变，仅额外激活对单位判处罚金（`unitFineRequired = true`）。
此对称基准与下文第153条第2款单位走私普通货物的三重结构非对称形成精确对照。 -/
theorem art151Para4And152Para3_unitIdenticalThresholds_and_dualPunishment_iff :
    (∀ f : WeaponsAmmoSmugglingFacts,
      (evaluateArt151Para1WeaponsAmmo.expected { f with actor := .unitActor }).1 =
        (evaluateArt151Para1WeaponsAmmo.expected { f with actor := .naturalPerson }).1 ∧
      (∀ sev band,
        evaluateArt151Para1WeaponsAmmo.expected { f with actor := .naturalPerson } =
          (.established, some (sev, band)) →
        evaluateArt151Para1WeaponsAmmo.expected { f with actor := .unitActor } =
          (.established, some (sev, { band with unitFineRequired := true })))) ∧
    (∀ f : CulturalRelicsSmugglingFacts,
      (evaluateArt151Para2CulturalRelics.expected { f with actor := .unitActor }).1 =
        (evaluateArt151Para2CulturalRelics.expected { f with actor := .naturalPerson }).1 ∧
      (∀ sev band,
        evaluateArt151Para2CulturalRelics.expected { f with actor := .naturalPerson } =
          (.established, some (sev, band)) →
        evaluateArt151Para2CulturalRelics.expected { f with actor := .unitActor } =
          (.established, some (sev, { band with unitFineRequired := true })))) ∧
    (∀ f : ObsceneArticlesSmugglingFacts,
      (evaluateArt152Para1ObsceneArticles.expected { f with actor := .unitActor }).1 =
        (evaluateArt152Para1ObsceneArticles.expected { f with actor := .naturalPerson }).1 ∧
      (∀ sev band,
        evaluateArt152Para1ObsceneArticles.expected { f with actor := .naturalPerson } =
          (.established, some (sev, band)) →
        evaluateArt152Para1ObsceneArticles.expected { f with actor := .unitActor } =
          (.established, some (sev, { band with unitFineRequired := true })))) ∧
    (∀ f : WasteSmugglingFacts,
      (evaluateArt152Para2Waste.expected { f with actor := .unitActor }).1 =
        (evaluateArt152Para2Waste.expected { f with actor := .naturalPerson }).1 ∧
      (∀ sev band,
        evaluateArt152Para2Waste.expected { f with actor := .naturalPerson } =
          (.established, some (sev, band)) →
        evaluateArt152Para2Waste.expected { f with actor := .unitActor } =
          (.established, some (sev, { band with unitFineRequired := true })))) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · rintro ⟨actor, act, gp, ngp, cs, ncs, gpt, pel, bul, s60, so60, unc, nuc, nuce, plot⟩
    cases act with
    | negated => exact ⟨rfl, fun _ _ h => nomatch h⟩
    | undetermined => exact ⟨rfl, fun _ _ h => nomatch h⟩
    | established => exact unitBandShift_threeWay _ _ _ _ _ _ _ _ _ _ _ _
  · rintro ⟨actor, dir, act, g1, g2, g3, fos, dmg, plot⟩
    cases dir with
    | inboundImport => exact ⟨rfl, fun _ _ h => nomatch h⟩
    | outboundExport =>
      cases act with
      | negated => exact ⟨rfl, fun _ _ h => nomatch h⟩
      | undetermined => exact ⟨rfl, fun _ _ h => nomatch h⟩
      | established => exact unitBandShift_threeWay _ _ _ _ _ _ _ _ _ _ _ _
  · rintro ⟨actor, act, purp, vid, aud, bk, ph, plot⟩
    cases hAnd : act.and purp with
    | negated =>
      dsimp only [evaluateArt152Para1ObsceneArticles]; rw [hAnd]
      exact ⟨rfl, fun _ _ h => nomatch h⟩
    | undetermined =>
      dsimp only [evaluateArt152Para1ObsceneArticles]; rw [hAnd]
      exact ⟨rfl, fun _ _ h => nomatch h⟩
    | established =>
      dsimp only [evaluateArt152Para1ObsceneArticles]; rw [hAnd]
      exact unitBandShift_threeWay _ _ _ _ _ _ _ _ _ _ _ _
  · rintro ⟨actor, dir, act, haz, nhaz, raw, sub, plot, esp⟩
    cases dir with
    | outboundExport => exact ⟨rfl, fun _ _ h => nomatch h⟩
    | inboundImport =>
      cases act with
      | negated => exact ⟨rfl, fun _ _ h => nomatch h⟩
      | undetermined => exact ⟨rfl, fun _ _ h => nomatch h⟩
      | established => exact unitBandShift_twoWay _ _ _ _ _ _ _ _

/-! ## 三、第153条走私普通货物、物品罪：自然人与单位 `1 : 2` 税额门槛、最高主刑与财产刑三重非对称、一年内二次行政处罚零税额入罪及反隐藏边界（《法释〔2014〕10号》第16、17、18、24条） -/

/-- 《法释〔2014〕10号》第16条第2款规定的五类走私普通货物、物品法定加重情节（将“其他严重情节”税额门槛由 50 万元降至 30 万元，将“其他特别严重情节”税额门槛由 250 万元降至 150 万元）。 -/
@[legal_model, legal_non_action] inductive Art153StatutoryAggravator where
  | syndicateRingleader
  | usingSpecialVehicle
  | bribingStateFunctionaryForSmuggling
  | instigatingOrUsingMinorsOrPregnantWomen
  | assemblingCrowdToObstructAntiSmuggling
  deriving DecidableEq, Repr

@[legal_model] def art153StatutoryAggravators :
    LegalModel (List Art153StatutoryAggravator) :=
  ⟨{ source := ⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
        "2014-09-10", 16, "2"⟩,
        "走私普通货物、物品，具有下列情形之一，偷逃应缴税额在三十万元以上不满五十万元的，应当认定为刑法第一百五十三条第一款规定的“其他严重情节”；偷逃应缴税额在一百五十万元以上不满二百五十万元的，应当认定为“其他特别严重情节”：\n（一）犯罪集团的首要分子；\n（二）使用特种车辆从事走私活动的；\n（三）为实施走私犯罪，向国家机关工作人员行贿的；\n（四）教唆、利用未成年人、孕妇等特殊人群走私的；\n（五）聚众阻挠缉私的。"⟩
     methods := [.literal]
     conclusion := "《法释〔2014〕10号》第16条第2款明列犯罪集团首要分子、使用特种车辆、向国家机关工作人员行贿、教唆利用未成年人或孕妇等特殊人群、聚众阻挠缉私五项升档情节。"
     scopeNote := "具备任一情形时，自然人第二档与第三档入档税额分别按 `60%` 折算为 `30,000,000` 分与 `150,000,000` 分。" },
   [.syndicateRingleader,
    .usingSpecialVehicle,
    .bribingStateFunctionaryForSmuggling,
    .instigatingOrUsingMinorsOrPregnantWomen,
    .assemblingCrowdToObstructAntiSmuggling]⟩

@[legal_model] def art153StatutoryAggravatorTerms :
    LegalModel.EnumerationMapping art153StatutoryAggravators :=
  art153StatutoryAggravators.mapAtoms [
    ("犯罪集团的首要分子", .syndicateRingleader),
    ("使用特种车辆", .usingSpecialVehicle),
    ("向国家机关工作人员行贿", .bribingStateFunctionaryForSmuggling),
    ("未成年人、孕妇", .instigatingOrUsingMinorsOrPregnantWomen),
    ("聚众阻挠缉私", .assemblingCrowdToObstructAntiSmuggling)]

/-- 《刑法》第153条第1款第（一）（二）（三）项与第2款对应的走私普通货物、物品三档量刑阶梯。 -/
@[legal_model, legal_non_action] inductive Art153TierOutcome where
  | tier1LargeTaxOrRepeatWithinYear
  | tier2HugeTaxOrSeriousPlot
  | tier3EspeciallyHugeTaxOrEspeciallySeriousPlot
  deriving DecidableEq, Repr

@[legal_model] def art153TierOutcomes :
    LegalModel (List Art153TierOutcome) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "1.1"
        "（一）走私货物、物品偷逃应缴税额较大或者一年内曾因走私被给予二次行政处罚后又走私的，处三年以下有期徒刑或者拘役，并处偷逃应缴税额一倍以上五倍以下罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "1.2"
          "（二）走私货物、物品偷逃应缴税额巨大或者有其他严重情节的，处三年以上十年以下有期徒刑，并处偷逃应缴税额一倍以上五倍以下罚金。",
        .relatedProvision, "第153条第1款第2项巨大或者其他严重情节档。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "1.3"
          "（三）走私货物、物品偷逃应缴税额特别巨大或者有其他特别严重情节的，处十年以上有期徒刑或者无期徒刑，并处偷逃应缴税额一倍以上五倍以下罚金或者没收财产。",
        .relatedProvision, "第153条第1款第3项特别巨大或者其他特别严重情节档。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第153条按偷逃应缴税额较大（或一年内二次行政处罚后又走私）、巨大（或严重情节）、特别巨大（或特别严重情节）三级递进。"
     scopeNote := "单位犯第153条之罪同样对应基本、情节严重、情节特别严重三档，但税额门槛、最高主刑及个人财产刑均与自然人不同。" },
   [.tier1LargeTaxOrRepeatWithinYear,
    .tier2HugeTaxOrSeriousPlot,
    .tier3EspeciallyHugeTaxOrEspeciallySeriousPlot]⟩

@[legal_model] def art153TierOutcomeTerms :
    LegalModel.EnumerationMapping art153TierOutcomes :=
  art153TierOutcomes.mapAtoms [
    ("偷逃应缴税额较大", .tier1LargeTaxOrRepeatWithinYear),
    ("偷逃应缴税额巨大", .tier2HugeTaxOrSeriousPlot),
    ("偷逃应缴税额特别巨大", .tier3EspeciallyHugeTaxOrEspeciallySeriousPlot)]

/-- 《刑法》第153条第1款第（一）项与《法释〔2014〕10号》第17条“一年内曾因走私被给予二次行政处罚后又走私”行政处罚前科与时间锚点结构。 -/
@[legal_model] structure RepeatSmugglingHistory where
  priorSmugglingAdminPenalties : Nat
  priorPenaltiesIncludedNonOrdinaryGoods : Bool := false
  firstAdminPenaltyEffectiveDay : Nat
  secondAdminPenaltyEffectiveDay : Nat
  oneYearDeadlineFromFirstPenaltyDay : Nat
  newSmugglingCommissionDay : Nat
  newActIsOrdinaryGoods : Bool

/-- 《法释〔2014〕10号》第17条“一年内曾因走私被给予二次行政处罚后又走私”构成判定：
1. 前科次数至少为 2 次（前二次行政处罚的走私行为**包括**走私普通货物、物品以及其他货物、物品，`priorPenaltiesIncludedNonOrdinaryGoods` 不构成排除事由）；
2. “一年内”严格以**因走私第一次受到行政处罚的生效之日**（`firstAdminPenaltyEffectiveDay`）与**“又走私”行为实施之日**（`newSmugglingCommissionDay`）的时间间隔计算确定（而非第二次处罚之日！）；
3. 后一次“又走私”行为**仅指走私普通货物、物品**（`newActIsOrdinaryGoods == true`）。 -/
@[legal_model] def qualifiesArt17RepeatSmuggling :
    LegalModel (RepeatSmugglingHistory → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
        "2014-09-10", 17, "1"⟩,
        "刑法第一百五十三条第一款规定的“一年内曾因走私被给予二次行政处罚后又走私”中的“一年内”，以因走私第一次受到行政处罚的生效之日与“又走私”行为实施之日的时间间隔计算确定；“被给予二次行政处罚”的走私行为，包括走私普通货物、物品以及其他货物、物品；“又走私”行为仅指走私普通货物、物品。"⟩
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "1.1"
          "（一）走私货物、物品偷逃应缴税额较大或者一年内曾因走私被给予二次行政处罚后又走私的，处三年以下有期徒刑或者拘役，并处偷逃应缴税额一倍以上五倍以下罚金。",
        .relatedProvision, "满足一年内二次走私行政处罚后又走私的，不受“偷逃应缴税额较大”（10万元）数额下限限制直接入罪。"⟩]
     methods := [.literal, .systematic]
     conclusion := "一年内二次行政处罚后又走私要求前科达2次、时间自第一次行政处罚生效日起至又走私实施日止不超过一年届满日，且第三次走私标的限于普通货物、物品。"
     scopeNote := "前二次走私行政处罚包含走私其他禁限物品的行政处罚，但第三次“又走私”若系非普通货物物品则不适用第153条第1款该项。" },
   fun h =>
     decide (2 ≤ h.priorSmugglingAdminPenalties ∧
             h.firstAdminPenaltyEffectiveDay ≤ h.secondAdminPenaltyEffectiveDay ∧
             h.secondAdminPenaltyEffectiveDay ≤ h.newSmugglingCommissionDay ∧
             h.newSmugglingCommissionDay ≤ h.oneYearDeadlineFromFirstPenaltyDay) &&
     h.newActIsOrdinaryGoods⟩

/-- 自然人走私普通货物、物品罪（《刑法》第153条第1款 ×《法释〔2014〕10号》第16条、第17条）案件事实输入。 -/
@[legal_model] structure Art153NaturalPersonFacts where
  smugglingOrdinaryGoodsCommitted : FactStatus
  evadedTaxFen : Nat
  aggravators : List Art153StatutoryAggravator := []
  repeatHistory : Option RepeatSmugglingHistory := none

/-- 自然人走私普通货物、物品罪完整定罪量刑模型（《刑法》第153条第1款 ×《法释〔2014〕10号》第16条、第17条）：
精确编码 `10,000,000` 分（10万元）、`50,000,000` 分（50万元）、`250,000,000` 分（250万元）三档税额阶梯、
五项严重情节下的 `30,000,000` 分（30万元）与 `150,000,000` 分（150万元）折算升档、一年内二次行政处罚后又走私的零税额门槛入罪，
以及全三档 `[1 × evadedTaxFen, 5 × evadedTaxFen]` 倍比罚金（第三档可选择没收财产）。 -/
@[legal_model] def evaluateArt153NaturalPerson :
    LegalModel (Art153NaturalPersonFacts → FactStatus × Option (Art153TierOutcome × SmugglingSentenceBand)) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "1"
        "走私本法第一百五十一条、第一百五十二条、第三百四十七条规定以外的货物、物品的，根据情节轻重，分别依照下列规定处罚："
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "1.1"
          "（一）走私货物、物品偷逃应缴税额较大或者一年内曾因走私被给予二次行政处罚后又走私的，处三年以下有期徒刑或者拘役，并处偷逃应缴税额一倍以上五倍以下罚金。",
        .relatedProvision, "第一档：0..36 个月 + 1..5 倍偷逃应缴税额罚金。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "1.2"
          "（二）走私货物、物品偷逃应缴税额巨大或者有其他严重情节的，处三年以上十年以下有期徒刑，并处偷逃应缴税额一倍以上五倍以下罚金。",
        .relatedProvision, "第二档：36..120 个月 + 1..5 倍偷逃应缴税额罚金。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "1.3"
          "（三）走私货物、物品偷逃应缴税额特别巨大或者有其他特别严重情节的，处十年以上有期徒刑或者无期徒刑，并处偷逃应缴税额一倍以上五倍以下罚金或者没收财产。",
        .relatedProvision, "第三档：120 个月以上或者无期徒刑 + 1..5 倍偷逃应缴税额罚金或者没收财产。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 16, "1"⟩,
          "走私普通货物、物品，偷逃应缴税额在十万元以上不满五十万元的，应当认定为刑法第一百五十三条第一款规定的“偷逃应缴税额较大”；偷逃应缴税额在五十万元以上不满二百五十万元的，应当认定为“偷逃应缴税额巨大”；偷逃应缴税额在二百五十万元以上的，应当认定为“偷逃应缴税额特别巨大”。"⟩,
        .authoritativeInterpretation, "自然人偷逃应缴税额三档基准分别为 10万元、50万元、250万元。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 16, "2"⟩,
          "走私普通货物、物品，具有下列情形之一，偷逃应缴税额在三十万元以上不满五十万元的，应当认定为刑法第一百五十三条第一款规定的“其他严重情节”；偷逃应缴税额在一百五十万元以上不满二百五十万元的，应当认定为“其他特别严重情节”：\n（一）犯罪集团的首要分子；\n（二）使用特种车辆从事走私活动的；\n（三）为实施走私犯罪，向国家机关工作人员行贿的；\n（四）教唆、利用未成年人、孕妇等特殊人群走私的；\n（五）聚众阻挠缉私的。"⟩,
        .authoritativeInterpretation, "具备五项加重情节之一时，30万元升入第二档，150万元升入第三档。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 17, "1"⟩,
          "刑法第一百五十三条第一款规定的“一年内曾因走私被给予二次行政处罚后又走私”中的“一年内”，以因走私第一次受到行政处罚的生效之日与“又走私”行为实施之日的时间间隔计算确定；“被给予二次行政处罚”的走私行为，包括走私普通货物、物品以及其他货物、物品；“又走私”行为仅指走私普通货物、物品。"⟩,
        .authoritativeInterpretation, "一年内二次走私行政处罚后又走私普通货物的，无最低税额门槛限制入第一档。"⟩]
     methods := [.literal, .systematic]
     conclusion := "自然人走私普通货物物品按 `10万/50万/250万元`（具加重情节时 `30万/150万元`）或一年内二次走私行政处罚前科定罪量刑，全三档均附加 `1..5` 倍偷逃应缴税额罚金（最高档可处无期徒刑及没收财产）。"
     scopeNote := "当偷逃税额已达第二档或第三档时，即使同时存在一年内二次行政处罚前科，亦依重档定罪量刑。" },
   fun f =>
     match f.smugglingOrdinaryGoodsCommitted with
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)
     | .established =>
       let hasAggravator := !f.aggravators.isEmpty
       let repeatQualifies :=
         match f.repeatHistory with
         | some h => qualifiesArt17RepeatSmuggling.expected h
         | none => false
       let bounds := taxMultipleFineBoundsFen.expected f.evadedTaxFen
       if decide (250_000_000 ≤ f.evadedTaxFen) ||
          (hasAggravator && decide (150_000_000 ≤ f.evadedTaxFen)) then
         (.established,
          some (.tier3EspeciallyHugeTaxOrEspeciallySeriousPlot,
                { custodial := .tenYearsOrMoreOrLife
                  personalProperty := .taxMultipleFineOneToFiveOrConfiscation
                  unitFineRequired := false
                  taxFineBoundsFen := some bounds }))
       else if decide (50_000_000 ≤ f.evadedTaxFen) ||
               (hasAggravator && decide (30_000_000 ≤ f.evadedTaxFen)) then
         (.established,
          some (.tier2HugeTaxOrSeriousPlot,
                { custodial := .threeToTenYearsFixedTerm
                  personalProperty := .taxMultipleFineOneToFive
                  unitFineRequired := false
                  taxFineBoundsFen := some bounds }))
       else if decide (10_000_000 ≤ f.evadedTaxFen) || repeatQualifies then
         (.established,
          some (.tier1LargeTaxOrRepeatWithinYear,
                { custodial := .upToThreeYearsOrDetention
                  personalProperty := .taxMultipleFineOneToFive
                  unitFineRequired := false
                  taxFineBoundsFen := some bounds }))
       else
         (.negated, none)⟩

/-- 单位走私普通货物、物品罪（《刑法》第153条第2款 ×《法释〔2014〕10号》第24条第2款）案件事实输入。 -/
@[legal_model] structure Art153UnitFacts where
  unitSmugglingOrdinaryGoodsCommitted : FactStatus
  evadedTaxFen : Nat

/-- 单位走私普通货物、物品罪定罪量刑模型（《刑法》第153条第2款 ×《法释〔2014〕10号》第24条第2款）：
1. 入罪与升档税额门槛为自然人基准税额的精确二倍：`20,000,000` 分（20万元）、`100,000,000` 分（100万元）、`500,000,000` 分（500万元）；
2. 对单位判处罚金（`unitFineRequired = true`），对直接负责的主管人员和其他直接责任人员**不判处个人罚金或没收财产**（`.noPersonalPropertyPenalty`）；
3. 在最高档“情节特别严重”（`≥ 500` 万元）下，直接责任人员主刑严格封顶于“处十年以上有期徒刑”（`.tenToFifteenYearsFixedTerm`，即 `120..180` 个月，**不含无期徒刑**）。 -/
@[legal_model] def evaluateArt153Unit :
    LegalModel (Art153UnitFacts → FactStatus × Option (Art153TierOutcome × SmugglingSentenceBand)) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "2"
        "单位犯前款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，处三年以下有期徒刑或者拘役；情节严重的，处三年以上十年以下有期徒刑；情节特别严重的，处十年以上有期徒刑。"
     supporting := [
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 24, "2"⟩,
          "单位犯走私普通货物、物品罪，偷逃应缴税额在二十万元以上不满一百万元的，应当依照刑法第一百五十三条第二款的规定，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，处三年以下有期徒刑或者拘役；偷逃应缴税额在一百万元以上不满五百万元的，应当认定为“情节严重”；偷逃应缴税额在五百万元以上的，应当认定为“情节特别严重”。"⟩,
        .authoritativeInterpretation, "《法释〔2014〕10号》第24条第2款确立单位走私普通货物物品 20万 / 100万 / 500万元三档税额标准。"⟩]
     methods := [.literal, .systematic]
     conclusion := "单位走私普通货物物品按 `20万/100万/500万元` 定罪量刑，对单位判处罚金，对直接责任人员处 `0..36`、`36..120` 或 `120..180` 个月定期自由刑，不适用无期徒刑与个人财产刑。"
     scopeNote := "以走私犯罪为主要活动而设立的机构不属单位犯罪，依自然人共同犯罪处理。" },
   fun f =>
     match f.unitSmugglingOrdinaryGoodsCommitted with
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)
     | .established =>
       if decide (500_000_000 ≤ f.evadedTaxFen) then
         (.established,
          some (.tier3EspeciallyHugeTaxOrEspeciallySeriousPlot,
                { custodial := .tenToFifteenYearsFixedTerm
                  personalProperty := .noPersonalPropertyPenalty
                  unitFineRequired := true
                  taxFineBoundsFen := none }))
       else if decide (100_000_000 ≤ f.evadedTaxFen) then
         (.established,
          some (.tier2HugeTaxOrSeriousPlot,
                { custodial := .threeToTenYearsFixedTerm
                  personalProperty := .noPersonalPropertyPenalty
                  unitFineRequired := true
                  taxFineBoundsFen := none }))
       else if decide (20_000_000 ≤ f.evadedTaxFen) then
         (.established,
          some (.tier1LargeTaxOrRepeatWithinYear,
                { custodial := .upToThreeYearsOrDetention
                  personalProperty := .noPersonalPropertyPenalty
                  unitFineRequired := true
                  taxFineBoundsFen := none }))
       else
         (.negated, none)⟩

/-- 定理 11（第153条第1款自然人走私普通货物物品三档税额阶梯、五项加重情节 `60%` 门槛折算与倍比罚金充要定理）：
对任意税额与加重情节列表给出三档定罪量刑的完整充要条件（`↔`），并核验 `9,999,999 / 10,000,000`、`29,999,999 / 30,000,000`、
`49,999,999 / 50,000,000`、`149,999,999 / 150,000,000`、`249,999,999 / 250,000,000` 分全部临界点与 `[1×, 5×]` 罚金区间。 -/
theorem art153Para1NaturalPerson_taxLadder_and_aggravatorDiscount_iff :
    (∀ tax : Nat,
      evaluateArt153NaturalPerson.expected
        { smugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := tax } = (.negated, none) ↔
        tax < 10_000_000) ∧
    (∀ tax : Nat,
      (∃ band, evaluateArt153NaturalPerson.expected
        { smugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := tax } =
        (.established, some (.tier1LargeTaxOrRepeatWithinYear, band))) ↔
        10_000_000 ≤ tax ∧ tax < 50_000_000) ∧
    (∀ tax : Nat,
      (∃ band, evaluateArt153NaturalPerson.expected
        { smugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := tax,
          aggravators := [.usingSpecialVehicle] } =
        (.established, some (.tier2HugeTaxOrSeriousPlot, band))) ↔
        30_000_000 ≤ tax ∧ tax < 150_000_000) ∧
    (∀ tax : Nat,
      (∃ band, evaluateArt153NaturalPerson.expected
        { smugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := tax,
          aggravators := [.bribingStateFunctionaryForSmuggling] } =
        (.established, some (.tier3EspeciallyHugeTaxOrEspeciallySeriousPlot, band))) ↔
        150_000_000 ≤ tax) ∧
    evaluateArt153NaturalPerson.expected
      { smugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := 9_999_999 } =
      (.negated, none) ∧
    evaluateArt153NaturalPerson.expected
      { smugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := 10_000_000 } =
      (.established,
       some (.tier1LargeTaxOrRepeatWithinYear,
             ⟨.upToThreeYearsOrDetention, .taxMultipleFineOneToFive, false, false, some (10_000_000, 50_000_000)⟩)) ∧
    evaluateArt153NaturalPerson.expected
      { smugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := 29_999_999,
        aggravators := [.syndicateRingleader] } =
      (.established,
       some (.tier1LargeTaxOrRepeatWithinYear,
             ⟨.upToThreeYearsOrDetention, .taxMultipleFineOneToFive, false, false, some (29_999_999, 149_999_995)⟩)) ∧
    evaluateArt153NaturalPerson.expected
      { smugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := 30_000_000,
        aggravators := [.syndicateRingleader] } =
      (.established,
       some (.tier2HugeTaxOrSeriousPlot,
             ⟨.threeToTenYearsFixedTerm, .taxMultipleFineOneToFive, false, false, some (30_000_000, 150_000_000)⟩)) ∧
    evaluateArt153NaturalPerson.expected
      { smugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := 49_999_999 } =
      (.established,
       some (.tier1LargeTaxOrRepeatWithinYear,
             ⟨.upToThreeYearsOrDetention, .taxMultipleFineOneToFive, false, false, some (49_999_999, 249_999_995)⟩)) ∧
    evaluateArt153NaturalPerson.expected
      { smugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := 50_000_000 } =
      (.established,
       some (.tier2HugeTaxOrSeriousPlot,
             ⟨.threeToTenYearsFixedTerm, .taxMultipleFineOneToFive, false, false, some (50_000_000, 250_000_000)⟩)) ∧
    evaluateArt153NaturalPerson.expected
      { smugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := 149_999_999,
        aggravators := [.assemblingCrowdToObstructAntiSmuggling] } =
      (.established,
       some (.tier2HugeTaxOrSeriousPlot,
             ⟨.threeToTenYearsFixedTerm, .taxMultipleFineOneToFive, false, false, some (149_999_999, 749_999_995)⟩)) ∧
    evaluateArt153NaturalPerson.expected
      { smugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := 150_000_000,
        aggravators := [.instigatingOrUsingMinorsOrPregnantWomen] } =
      (.established,
       some (.tier3EspeciallyHugeTaxOrEspeciallySeriousPlot,
             ⟨.tenYearsOrMoreOrLife, .taxMultipleFineOneToFiveOrConfiscation, false, false,
              some (150_000_000, 750_000_000)⟩)) ∧
    evaluateArt153NaturalPerson.expected
      { smugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := 249_999_999 } =
      (.established,
       some (.tier2HugeTaxOrSeriousPlot,
             ⟨.threeToTenYearsFixedTerm, .taxMultipleFineOneToFive, false, false, some (249_999_999, 1_249_999_995)⟩)) ∧
    evaluateArt153NaturalPerson.expected
      { smugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := 250_000_000 } =
      (.established,
       some (.tier3EspeciallyHugeTaxOrEspeciallySeriousPlot,
             ⟨.tenYearsOrMoreOrLife, .taxMultipleFineOneToFiveOrConfiscation, false, false,
              some (250_000_000, 1_250_000_000)⟩)) := by
  refine ⟨?_, ?_, ?_, ?_, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  · intro tax
    dsimp only [evaluateArt153NaturalPerson]
    by_cases h3 : 250_000_000 ≤ tax
    · simp [h3]; omega
    · by_cases h2 : 50_000_000 ≤ tax
      · simp [h3, h2]; omega
      · by_cases h1 : 10_000_000 ≤ tax
        · simp [h3, h2, h1]
        · simp [h3, h2, h1]; omega
  · intro tax
    dsimp only [evaluateArt153NaturalPerson]
    by_cases h3 : 250_000_000 ≤ tax
    · simp [h3]; try omega
    · by_cases h2 : 50_000_000 ≤ tax
      · simp [h3, h2]; try omega
      · by_cases h1 : 10_000_000 ≤ tax
        · simp [h3, h2, h1]; try omega
        · simp [h3, h2, h1]; try omega
  · intro tax
    dsimp only [evaluateArt153NaturalPerson]
    by_cases h3a : 250_000_000 ≤ tax
    · simp [h3a]; try omega
    · by_cases h3b : 150_000_000 ≤ tax
      · simp [h3a, h3b]; try omega
      · by_cases h2a : 50_000_000 ≤ tax
        · simp [h3a, h3b, h2a]; try omega
        · by_cases h2b : 30_000_000 ≤ tax
          · simp [h3a, h3b, h2a, h2b]; try omega
          · by_cases h1 : 10_000_000 ≤ tax
            · simp [h3a, h3b, h2a, h2b, h1]; try omega
            · simp [h3a, h3b, h2a, h2b, h1]; try omega
  · intro tax
    dsimp only [evaluateArt153NaturalPerson]
    by_cases h3a : 250_000_000 ≤ tax
    · simp [h3a]; omega
    · by_cases h3b : 150_000_000 ≤ tax
      · simp [h3a, h3b]
      · by_cases h2a : 50_000_000 ≤ tax
        · simp [h3a, h3b, h2a]
        · by_cases h2b : 30_000_000 ≤ tax
          · simp [h3a, h3b, h2a, h2b]
          · by_cases h1 : 10_000_000 ≤ tax
            · simp [h3a, h3b, h2a, h2b, h1]
            · simp [h3a, h3b, h2a, h2b, h1]

/-- 定理 12（第153条第1款第（一）项 ×《法释〔2014〕10号》第17条：一年内二次走私行政处罚后又走私的零税额入罪与首罚生效日起算边界定理）：
证明：
1. **零最低税额门槛**：只要符合《法释〔2014〕10号》第17条要件，即便 `evadedTaxFen < 10,000,000`（包括 `evadedTaxFen = 0` 或 `1` 分），
   行为人一律进入 `0..36` 个月刑事追诉档位（`tier1LargeTaxOrRepeatWithinYear`）；
2. **首罚生效日严格起算**：即便自第二次行政处罚生效日起算未满一年，只要超出自第一次行政处罚生效日起算的一年届满日（如 `newDay = deadline + 1`），且税额不满 `10` 万元，即严格排除入罪；
3. **前宽后严标的非对称**：前二次行政处罚包含走私其他禁限物品不影响构成，但第三次“又走私”若非普通货物物品（`newActIsOrdinaryGoods = false`）则不触发本项。 -/
theorem art153RepeatSmuggling_zeroTaxThresholdEntry_and_firstPenaltyAnchor_iff :
    -- 1. 对任意低税额（0 分 .. 9,999,999 分），满足第17条要件即直接入罪处 0..36 个月
    (∀ (tax : Nat) (h : RepeatSmugglingHistory),
      tax < 10_000_000 →
      qualifiesArt17RepeatSmuggling.expected h = true →
      evaluateArt153NaturalPerson.expected
        { smugglingOrdinaryGoodsCommitted := .established,
          evadedTaxFen := tax,
          repeatHistory := some h } =
        (.established,
         some (.tier1LargeTaxOrRepeatWithinYear,
               ⟨.upToThreeYearsOrDetention, .taxMultipleFineOneToFive, false, false, some (tax, 5 * tax)⟩))) ∧
    -- 2. 前二次处罚涉及非普通货物（priorPenaltiesIncludedNonOrdinaryGoods = true）仍成立第17条入罪
    qualifiesArt17RepeatSmuggling.expected
      { priorSmugglingAdminPenalties := 2
        priorPenaltiesIncludedNonOrdinaryGoods := true
        firstAdminPenaltyEffectiveDay := 100
        secondAdminPenaltyEffectiveDay := 300
        oneYearDeadlineFromFirstPenaltyDay := 465
        newSmugglingCommissionDay := 465
        newActIsOrdinaryGoods := true } = true ∧
    -- 3. 距第二次处罚仅 166 天，但距第一次处罚生效日超一年届满日 1 天（466 > 465）-> 不成立第17条，低税额出罪
    evaluateArt153NaturalPerson.expected
      { smugglingOrdinaryGoodsCommitted := .established
        evadedTaxFen := 500_000
        repeatHistory := some
          { priorSmugglingAdminPenalties := 2
            firstAdminPenaltyEffectiveDay := 100
            secondAdminPenaltyEffectiveDay := 300
            oneYearDeadlineFromFirstPenaltyDay := 465
            newSmugglingCommissionDay := 466
            newActIsOrdinaryGoods := true } } = (.negated, none) ∧
    -- 4. 前科仅 1 次行政处罚或第三次“又走私”非普通货物 -> 不成立第17条
    qualifiesArt17RepeatSmuggling.expected
      { priorSmugglingAdminPenalties := 1
        firstAdminPenaltyEffectiveDay := 100
        secondAdminPenaltyEffectiveDay := 200
        oneYearDeadlineFromFirstPenaltyDay := 465
        newSmugglingCommissionDay := 250
        newActIsOrdinaryGoods := true } = false ∧
    qualifiesArt17RepeatSmuggling.expected
      { priorSmugglingAdminPenalties := 2
        firstAdminPenaltyEffectiveDay := 100
        secondAdminPenaltyEffectiveDay := 200
        oneYearDeadlineFromFirstPenaltyDay := 465
        newSmugglingCommissionDay := 250
        newActIsOrdinaryGoods := false } = false := by
  refine ⟨?_, rfl, rfl, rfl, rfl⟩
  intro tax h hLt hQual
  have hNot3 : ¬ (250_000_000 ≤ tax) := by omega
  have hNot2 : ¬ (50_000_000 ≤ tax) := by omega
  have hNot1 : ¬ (10_000_000 ≤ tax) := by omega
  simp [evaluateArt153NaturalPerson, taxMultipleFineBoundsFen, hNot3, hNot2, hNot1, hQual]

/-- 定理 13（反隐藏法源边界定理：一年内二次行政处罚后又走私零税额/微额税款下 `[1×, 5×]` 倍比罚金坍缩与总则第52条最低罚金张力）：
忠实暴露《刑法》第153条第1款第（一）项“并处偷逃应缴税额一倍以上五倍以下罚金”与零税额门槛入罪之间的立法文义边界，绝不作静默保底掩盖：
1. 当一年内二次走私行政处罚后第三次走私普通货物物品偷逃应缴税额 `evadedTaxFen = 0`（如涉零关税/免税目录普通货物或无可计应缴税额）时，
   定罪仍为 `.established` 且法定要求**并处**倍比罚金（`.taxMultipleFineOneToFive`），但 `[1 × evadedTaxFen, 5 × evadedTaxFen]` **精确坍缩为 `(0, 0)`**，
   落入该文义区间的唯一整数分罚金为 `0` 分；
2. 对任意正的司法罚金保底下限 `minFineFen > 0`（例如参照总则第52条罚金裁量实务中成年人罚金最低数额一千元即 `100,000` 分），
   只要 `5 * evadedTaxFen < minFineFen`（如 `evadedTaxFen < 20,000` 分即不满 200 元），**不存在任何罚金数额 `f : Nat` 能同时满足分则第153条第1款“五倍以下”上限与该最低罚金下限**。 -/
theorem art153RepeatSmuggling_zeroTaxFineCollapse_and_art52Tension_noHiding :
    let validRepeat : RepeatSmugglingHistory :=
      { priorSmugglingAdminPenalties := 2
        firstAdminPenaltyEffectiveDay := 1
        secondAdminPenaltyEffectiveDay := 180
        oneYearDeadlineFromFirstPenaltyDay := 366
        newSmugglingCommissionDay := 300
        newActIsOrdinaryGoods := true }
    -- (a) evadedTaxFen = 0 时已构成犯罪，但倍比罚金闭区间精确坍缩为 (0, 0)
    evaluateArt153NaturalPerson.expected
      { smugglingOrdinaryGoodsCommitted := .established
        evadedTaxFen := 0
        repeatHistory := some validRepeat } =
      (.established,
       some (.tier1LargeTaxOrRepeatWithinYear,
             ⟨.upToThreeYearsOrDetention, .taxMultipleFineOneToFive, false, false, some (0, 0)⟩)) ∧
    taxMultipleFineBoundsFen.expected 0 = (0, 0) ∧
    (∀ fineFen : Nat,
      (let (lo, hi) := taxMultipleFineBoundsFen.expected 0; lo ≤ fineFen ∧ fineFen ≤ hi) ↔
        fineFen = 0) ∧
    -- (b) 一般化不可能性：每当 5 * evadedTaxFen < minFineFen（含 minFineFen = 100,000 分且 evadedTaxFen ≤ 19,999 分），分则五倍上限与保底下限交集为空
    (∀ evadedTaxFen minFineFen : Nat,
      5 * evadedTaxFen < minFineFen →
      ¬ ∃ fineFen : Nat,
          (let (lo, hi) := taxMultipleFineBoundsFen.expected evadedTaxFen
           lo ≤ fineFen ∧ fineFen ≤ hi) ∧
          minFineFen ≤ fineFen) ∧
    ¬ ∃ fineFen : Nat,
        (let (lo, hi) := taxMultipleFineBoundsFen.expected 19_999
         lo ≤ fineFen ∧ fineFen ≤ hi) ∧
        100_000 ≤ fineFen := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩
  · intro fineFen
    dsimp only [taxMultipleFineBoundsFen]
    omega
  · intro evadedTaxFen minFineFen hLt ⟨fineFen, ⟨_, hHi⟩, hMin⟩
    dsimp only [taxMultipleFineBoundsFen] at hHi
    omega
  · rintro ⟨fineFen, ⟨_, hHi⟩, hMin⟩
    omega

/-- 定理 14（第153条第2款 ×《法释〔2014〕10号》第24条第2款：单位走私普通货物物品 `20万 / 100万 / 500万元` 阶梯充要定理）：
对任意税额给出单位走私普通货物、物品罪不构成犯罪及第一、二、三档的完整充要条件（`↔`）与全部精确分界点。 -/
theorem art153Para2UnitSmuggling_2xThresholds_and_responsiblePersonLadder_iff :
    (∀ tax : Nat,
      evaluateArt153Unit.expected
        { unitSmugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := tax } = (.negated, none) ↔
        tax < 20_000_000) ∧
    (∀ tax : Nat,
      evaluateArt153Unit.expected
        { unitSmugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := tax } =
        (.established,
         some (.tier1LargeTaxOrRepeatWithinYear,
               ⟨.upToThreeYearsOrDetention, .noPersonalPropertyPenalty, true, false, none⟩)) ↔
        20_000_000 ≤ tax ∧ tax < 100_000_000) ∧
    (∀ tax : Nat,
      evaluateArt153Unit.expected
        { unitSmugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := tax } =
        (.established,
         some (.tier2HugeTaxOrSeriousPlot,
               ⟨.threeToTenYearsFixedTerm, .noPersonalPropertyPenalty, true, false, none⟩)) ↔
        100_000_000 ≤ tax ∧ tax < 500_000_000) ∧
    (∀ tax : Nat,
      evaluateArt153Unit.expected
        { unitSmugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := tax } =
        (.established,
         some (.tier3EspeciallyHugeTaxOrEspeciallySeriousPlot,
               ⟨.tenToFifteenYearsFixedTerm, .noPersonalPropertyPenalty, true, false, none⟩)) ↔
        500_000_000 ≤ tax) ∧
    evaluateArt153Unit.expected
      { unitSmugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := 19_999_999 } =
      (.negated, none) ∧
    evaluateArt153Unit.expected
      { unitSmugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := 99_999_999 } =
      (.established,
       some (.tier1LargeTaxOrRepeatWithinYear,
             ⟨.upToThreeYearsOrDetention, .noPersonalPropertyPenalty, true, false, none⟩)) ∧
    evaluateArt153Unit.expected
      { unitSmugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := 499_999_999 } =
      (.established,
       some (.tier2HugeTaxOrSeriousPlot,
             ⟨.threeToTenYearsFixedTerm, .noPersonalPropertyPenalty, true, false, none⟩)) := by
  refine ⟨?_, ?_, ?_, ?_, rfl, rfl, rfl⟩
  · intro tax
    dsimp only [evaluateArt153Unit]
    by_cases h3 : 500_000_000 ≤ tax
    · simp [h3]; omega
    · by_cases h2 : 100_000_000 ≤ tax
      · simp [h3, h2]; omega
      · by_cases h1 : 20_000_000 ≤ tax
        · simp [h3, h2, h1]
        · simp [h3, h2, h1]; omega
  · intro tax
    dsimp only [evaluateArt153Unit]
    by_cases h3 : 500_000_000 ≤ tax
    · simp [h3]; try omega
    · by_cases h2 : 100_000_000 ≤ tax
      · simp [h3, h2]; try omega
      · by_cases h1 : 20_000_000 ≤ tax
        · simp [h3, h2, h1]; try omega
        · simp [h3, h2, h1]; try omega
  · intro tax
    dsimp only [evaluateArt153Unit]
    by_cases h3 : 500_000_000 ≤ tax
    · simp [h3]; try omega
    · by_cases h2 : 100_000_000 ≤ tax
      · simp [h3, h2]; try omega
      · by_cases h1 : 20_000_000 ≤ tax
        · simp [h3, h2, h1]; try omega
        · simp [h3, h2, h1]; try omega
  · intro tax
    dsimp only [evaluateArt153Unit]
    by_cases h3 : 500_000_000 ≤ tax
    · simp [h3]
    · by_cases h2 : 100_000_000 ≤ tax
      · simp [h3, h2]
      · by_cases h1 : 20_000_000 ≤ tax
        · simp [h3, h2, h1]
        · simp [h3, h2, h1]

/-- 定理 15（第153条第1款自然人 vs 第153条第2款单位走私普通货物物品的三重结构非对称主定理）：
在全税额域 `tax : Nat` 上严格证明第153条第1款与第2款（异于第151条第4款、第152条第3款同标双罚）的三重法定非对称：
1. **`1 : 2` 税额错位带**：
   - 当 `10,000,000 ≤ tax < 20,000_000`（10万至不满20万元）时，自然人**构成犯罪**（`0..36` 个月 + `1..5` 倍罚金），单位**不构成犯罪**；
   - 当 `50,000,000 ≤ tax < 100,000_000`（50万至不满100万元）时，自然人处于第二档（`36..120` 个月），单位仅处于第一档（`0..36` 个月）；
   - 当 `250,000,000 ≤ tax < 500,000_000`（250万至不满500万元）时，自然人已升入可处**无期徒刑+没收财产**的第三档，单位责任人仍停留在第二档（`36..120` 个月）；
2. **最高档自由刑上限非对称（无期徒刑 vs 十五年 `180` 个月封顶）**：
   即便偷逃应缴税额达到 `500,000,000` 分（500万元）以上，单位直接负责的主管人员和其他直接责任人员主刑亦严格封顶于
   `.tenToFifteenYearsFixedTerm`（`120..180` 个月，`smugglingAllowsLife = false`），**绝不适用无期徒刑**；而自然人在 `≥ 250` 万元即面临无期徒刑（`smugglingAllowsLife = true`）；
3. **个人财产刑非对称**：自然人在全部入罪档位均须并处个人 `1..5` 倍罚金（或没收财产），而单位犯罪中罚金仅判处给单位，直接责任人员在全部三档均**无任何个人罚金或没收财产**。 -/
theorem art153Para1_vs_art153Para2_tripleAsymmetry_threshold_lifeCeiling_and_fine :
    20_000_000 = 2 * 10_000_000 ∧
    100_000_000 = 2 * 50_000_000 ∧
    500_000_000 = 2 * 250_000_000 ∧
    -- 1(a). [10万, 20万) 自然人入罪 vs 单位无罪
    (∀ tax : Nat,
      10_000_000 ≤ tax → tax < 20_000_000 →
      (evaluateArt153NaturalPerson.expected
        { smugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := tax }).1 = .established ∧
      evaluateArt153Unit.expected
        { unitSmugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := tax } = (.negated, none)) ∧
    -- 1(b). [50万, 100万) 自然人第二档 (36..120m) vs 单位第一档 (0..36m)
    (∀ tax : Nat,
      50_000_000 ≤ tax → tax < 100_000_000 →
      (∃ bN, evaluateArt153NaturalPerson.expected
        { smugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := tax } =
        (.established, some (.tier2HugeTaxOrSeriousPlot, bN)) ∧
        bN.custodial = .threeToTenYearsFixedTerm) ∧
      (∃ bU, evaluateArt153Unit.expected
        { unitSmugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := tax } =
        (.established, some (.tier1LargeTaxOrRepeatWithinYear, bU)) ∧
        bU.custodial = .upToThreeYearsOrDetention)) ∧
    -- 1(c). [250万, 500万) 自然人第三档（可处无期）vs 单位第二档 (36..120m)
    (∀ tax : Nat,
      250_000_000 ≤ tax → tax < 500_000_000 →
      (∃ bN, evaluateArt153NaturalPerson.expected
        { smugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := tax } =
        (.established, some (.tier3EspeciallyHugeTaxOrEspeciallySeriousPlot, bN)) ∧
        smugglingAllowsLife.expected bN.custodial = true) ∧
      (∃ bU, evaluateArt153Unit.expected
        { unitSmugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := tax } =
        (.established, some (.tier2HugeTaxOrSeriousPlot, bU)) ∧
        bU.custodial = .threeToTenYearsFixedTerm ∧
        smugglingAllowsLife.expected bU.custodial = false)) ∧
    -- 2 & 3. ≥ 500万：两者同处第三档，但自然人可处无期徒刑+1..5倍罚金或没收财产，单位责任人严格封顶 120..180 个月（无无期）且无个人财产刑
    (∀ tax : Nat,
      500_000_000 ≤ tax →
      ∃ bN bU,
        evaluateArt153NaturalPerson.expected
          { smugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := tax } =
          (.established, some (.tier3EspeciallyHugeTaxOrEspeciallySeriousPlot, bN)) ∧
        evaluateArt153Unit.expected
          { unitSmugglingOrdinaryGoodsCommitted := .established, evadedTaxFen := tax } =
          (.established, some (.tier3EspeciallyHugeTaxOrEspeciallySeriousPlot, bU)) ∧
        smugglingAllowsLife.expected bN.custodial = true ∧
        bN.personalProperty = .taxMultipleFineOneToFiveOrConfiscation ∧
        bU.custodial = .tenToFifteenYearsFixedTerm ∧
        smugglingFixedTermMonthBounds.expected bU.custodial = some (120, 180) ∧
        smugglingAllowsLife.expected bU.custodial = false ∧
        bU.personalProperty = .noPersonalPropertyPenalty ∧
        bU.unitFineRequired = true) := by
  refine ⟨rfl, rfl, rfl, ?_, ?_, ?_, ?_⟩
  · intro tax hLo hHi
    have hNot3N : ¬ (250_000_000 ≤ tax) := by omega
    have hNot2N : ¬ (50_000_000 ≤ tax) := by omega
    have hNot3U : ¬ (500_000_000 ≤ tax) := by omega
    have hNot2U : ¬ (100_000_000 ≤ tax) := by omega
    have hNot1U : ¬ (20_000_000 ≤ tax) := by omega
    simp [evaluateArt153NaturalPerson, evaluateArt153Unit, hLo, hNot3N, hNot2N, hNot3U, hNot2U, hNot1U]
  · intro tax hLo hHi
    have hNot3N : ¬ (250_000_000 ≤ tax) := by omega
    have hNot3U : ¬ (500_000_000 ≤ tax) := by omega
    have hNot2U : ¬ (100_000_000 ≤ tax) := by omega
    have h1U : 20_000_000 ≤ tax := by omega
    simp [evaluateArt153NaturalPerson, evaluateArt153Unit, hLo, hNot3N, hNot3U, hNot2U, h1U]
  · intro tax hLo hHi
    have hNot3U : ¬ (500_000_000 ≤ tax) := by omega
    have h2U : 100_000_000 ≤ tax := by omega
    simp [evaluateArt153NaturalPerson, evaluateArt153Unit, smugglingAllowsLife, hLo, hNot3U, h2U]
  · intro tax hLo
    have h3N : 250_000_000 ≤ tax := by omega
    simp [evaluateArt153NaturalPerson, evaluateArt153Unit, smugglingAllowsLife,
          smugglingFixedTermMonthBounds, hLo, h3N]

/-- 《刑法》第153条第3款与《法释〔2014〕10号》第18条单票走私批次的税额核定与已处理状态结构。 -/
@[legal_model] structure SmugglingTaxBatch where
  commissionTimeDeterminable : Bool
  commissionTimeTariffFen : Nat
  commissionTimeImportStageTaxFen : Nat
  discoveryTimeTariffFen : Nat
  discoveryTimeImportStageTaxFen : Nat
  handledAdministratively : Bool := false
  handledCriminally : Bool := false

/-- 《法释〔2014〕10号》第18条第1款单票“应缴税额”计算：
包含进出口关税与进口环节海关代征税之和；行为实施时间可确定时按实施时税则税率汇率完税价格计算，不能确定时按案发时计算。 -/
@[legal_model] def batchPayableTaxFen :
    LegalModel (SmugglingTaxBatch → Nat) :=
  ⟨{ source := ⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
        "2014-09-10", 18, "1"⟩,
        "刑法第一百五十三条规定的“应缴税额”，包括进出口货物、物品应当缴纳的进出口关税和进口环节海关代征税的税额。应缴税额以走私行为实施时的税则、税率、汇率和完税价格计算；多次走私的，以每次走私行为实施时的税则、税率、汇率和完税价格逐票计算；走私行为实施时间不能确定的，以案发时的税则、税率、汇率和完税价格计算。"⟩
     methods := [.literal]
     conclusion := "单次走私应缴税额等于进出口关税加进口环节海关代征税，按实施时间能否查明在实施时基准与案发时基准之间精确选择。"
     scopeNote := "多次走私采取逐票核定后累加，而非将不同时期货物按单一时点混同估价。" },
   fun b =>
     if b.commissionTimeDeterminable then
       b.commissionTimeTariffFen + b.commissionTimeImportStageTaxFen
     else
       b.discoveryTimeTariffFen + b.discoveryTimeImportStageTaxFen⟩

/-- 《刑法》第153条第3款联读《法释〔2014〕10号》第18条第2款“对多次走私未经处理的，按照累计走私货物、物品的偷逃应缴税额处罚”：
严格过滤既未经行政处理亦未经刑事处理（`!handledAdministratively && !handledCriminally`）的批次逐票累加偷逃应缴税额。 -/
@[legal_model] def accumulateUnhandledSmugglingTaxFen :
    LegalModel (List SmugglingTaxBatch → Nat) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 153 "3"
        "对多次走私未经处理的，按照累计走私货物、物品的偷逃应缴税额处罚。"
     supporting := [
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 18, "2"⟩,
          "刑法第一百五十三条第三款规定的“多次走私未经处理”，包括未经行政处理和刑事处理。"⟩,
        .authoritativeInterpretation, "已受过行政处理或刑事处理的走私批次均不属于“未经处理”，不得纳入第153条第3款累计税额重复评价。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 18, "1"⟩,
          "刑法第一百五十三条规定的“应缴税额”，包括进出口货物、物品应当缴纳的进出口关税和进口环节海关代征税的税额。应缴税额以走私行为实施时的税则、税率、汇率和完税价格计算；多次走私的，以每次走私行为实施时的税则、税率、汇率和完税价格逐票计算；走私行为实施时间不能确定的，以案发时的税则、税率、汇率和完税价格计算。"⟩,
        .authoritativeInterpretation, "多次走私逐票按各自实施时（或案发时）核定关税与代征税后累加。"⟩]
     methods := [.literal, .systematic]
     conclusion := "仅既未经行政处理亦未经刑事处理的走私批次计入第153条第3款累计偷逃应缴税额。"
     scopeNote := "已受行政处罚的前二次走私只能作为第153条第1款第1项前科次数评价，其已处理税额不得再并入第三次走私税额重复累加。" },
   fun batches =>
     batches.foldr
       (fun b acc =>
         if (!b.handledAdministratively) && (!b.handledCriminally) then
           batchPayableTaxFen.expected b + acc
         else
           acc)
       0⟩

/-- 定理 16（第153条第3款 ×《法释〔2014〕10号》第18条：逐票关税代征税时点选择、已受行政/刑事处理批次排除与累计单调性定理）：
证明：(1) 实施时间可确定与不可确定时精确切换实施时/案发时关税+进口环节代征税；
(2) 凡已受行政处理或刑事处理的批次对累计税额贡献严格为 `0`（防止与第17条前科重复计税）；
(3) 未经处理的批次追加满足严格可加单调性，且三次单票不满 10 万元（如各 4 万元 = `4,000,000` 分）的未处理走私累计达 `12,000,000` 分即跨越自然人入罪线。 -/
theorem art153Para3CumulativeUnhandledTax_exclusionOfHandled_and_monotonicity :
    -- 1. 实施时点 vs 案发时点逐票关税+代征税核定
    (∀ b : SmugglingTaxBatch,
      batchPayableTaxFen.expected { b with commissionTimeDeterminable := true } =
        b.commissionTimeTariffFen + b.commissionTimeImportStageTaxFen ∧
      batchPayableTaxFen.expected { b with commissionTimeDeterminable := false } =
        b.discoveryTimeTariffFen + b.discoveryTimeImportStageTaxFen) ∧
    -- 2. 已受行政处理或已受刑事处理的批次在头部追加不改变累计未处理税额
    (∀ (b : SmugglingTaxBatch) (rest : List SmugglingTaxBatch),
      (b.handledAdministratively = true ∨ b.handledCriminally = true) →
        accumulateUnhandledSmugglingTaxFen.expected (b :: rest) =
          accumulateUnhandledSmugglingTaxFen.expected rest) ∧
    -- 3. 既未受行政处理亦未受刑事处理的批次精确贡献其逐票应缴税额且单调不减
    (∀ (b : SmugglingTaxBatch) (rest : List SmugglingTaxBatch),
      b.handledAdministratively = false →
      b.handledCriminally = false →
        accumulateUnhandledSmugglingTaxFen.expected (b :: rest) =
          batchPayableTaxFen.expected b + accumulateUnhandledSmugglingTaxFen.expected rest ∧
        accumulateUnhandledSmugglingTaxFen.expected rest ≤
          accumulateUnhandledSmugglingTaxFen.expected (b :: rest)) ∧
    -- 4. 三票单次仅 4 万元（各 < 10 万元）未处理批次累计达 12 万元 -> 自然人入罪，若其中一票已行政处理则剩 8 万元 -> 不满 10 万元
    (let b4w : SmugglingTaxBatch :=
       { commissionTimeDeterminable := true
         commissionTimeTariffFen := 2_500_000
         commissionTimeImportStageTaxFen := 1_500_000
         discoveryTimeTariffFen := 0
         discoveryTimeImportStageTaxFen := 0 }
     let b4wAdminHandled := { b4w with handledAdministratively := true }
     accumulateUnhandledSmugglingTaxFen.expected [b4w, b4w, b4w] = 12_000_000 ∧
     accumulateUnhandledSmugglingTaxFen.expected [b4w, b4wAdminHandled, b4w] = 8_000_000 ∧
     (evaluateArt153NaturalPerson.expected
       { smugglingOrdinaryGoodsCommitted := .established
         evadedTaxFen := accumulateUnhandledSmugglingTaxFen.expected [b4w, b4w, b4w] }).1 = .established ∧
     evaluateArt153NaturalPerson.expected
       { smugglingOrdinaryGoodsCommitted := .established
         evadedTaxFen := accumulateUnhandledSmugglingTaxFen.expected [b4w, b4wAdminHandled, b4w] } =
       (.negated, none)) := by
  refine ⟨fun _ => ⟨rfl, rfl⟩, ?_, ?_, ⟨rfl, rfl, rfl, rfl⟩⟩
  · intro b rest hHandled
    rcases hHandled with hA | hC
    · simp [accumulateUnhandledSmugglingTaxFen, hA]
    · simp [accumulateUnhandledSmugglingTaxFen, hC]
  · intro b rest hA hC
    simp [accumulateUnhandledSmugglingTaxFen, hA, hC]


/-! ## 四、保税减免税后续销售、间接准走私、许可证越界分流、藏匿既遂、通谋共犯及第157条武装掩护 vs 暴力抗拒缉私二元对偶（第154至157条、第277条 ×《法释〔2014〕10号》第19至23、25条） -/

/-- 《刑法》第154条第（一）（二）项与《法释〔2014〕10号》第19条界定的两类海关监管特惠货物标的。 -/
@[legal_model, legal_non_action] inductive Art154BondedOrTaxExemptKind where
  | bondedProcessingOrWarehouseGoods
  | specificTaxReducedOrExemptGoods
  deriving DecidableEq, Repr

@[legal_model] def art154BondedOrTaxExemptKinds :
    LegalModel (List Art154BondedOrTaxExemptKind) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 154 "1.1"
        "（一）未经海关许可并且未补缴应缴税额，擅自将批准进口的来料加工、来件装配、补偿贸易的原材料、零件、制成品、设备等保税货物，在境内销售牟利的；"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 154 "1.2"
          "（二）未经海关许可并且未补缴应缴税额，擅自将特定减税、免税进口的货物、物品，在境内销售牟利的。",
        .relatedProvision, "第154条第2项特定减税、免税进口货物、物品。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第154条后续走私涵盖保税货物（含来料加工、来件装配、补偿贸易及保税仓库/保税区/免税店货物）与特定减税、免税进口货物物品两类监管标的。"
     scopeNote := "保税货物具体外延由《法释〔2014〕10号》第19条界定。" },
   [.bondedProcessingOrWarehouseGoods, .specificTaxReducedOrExemptGoods]⟩

@[legal_model] def art154BondedOrTaxExemptKindTerms :
    LegalModel.EnumerationMapping art154BondedOrTaxExemptKinds :=
  art154BondedOrTaxExemptKinds.mapAtoms [
    ("保税货物", .bondedProcessingOrWarehouseGoods),
    ("特定减税、免税", .specificTaxReducedOrExemptGoods)]

/-- 《刑法》第154条擅自销售保税货物、特定减免税货物案件事实输入。 -/
@[legal_model] structure Art154BondedSaleFacts where
  actor : SmugglingActorKind
  goodsKind : Art154BondedOrTaxExemptKind
  withoutCustomsPermission : FactStatus
  unpaidPayableTax : FactStatus
  unauthorizedDomesticSaleForProfit : FactStatus
  evadedTaxFen : Nat
  naturalAggravators : List Art153StatutoryAggravator := []
  naturalRepeatHistory : Option RepeatSmugglingHistory := none

/-- 《刑法》第154条联读《法释〔2014〕10号》第19条后续走私定罪量刑模型：
严格核验“未经海关许可 ∧ 未补缴应缴税额 ∧ 擅自在境内销售牟利”三重违反监管要件，构成犯罪的统一转致第153条（区分自然人与单位）定罪处罚。 -/
@[legal_model] def evaluateArt154BondedOrTaxExemptSale :
    LegalModel (Art154BondedSaleFacts → FactStatus × Option (SmugglingOffenceCharge × Art153TierOutcome × SmugglingSentenceBand)) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 154 "1"
        "下列走私行为，根据本节规定构成犯罪的，依照本法第一百五十三条的规定定罪处罚："
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 154 "1.1"
          "（一）未经海关许可并且未补缴应缴税额，擅自将批准进口的来料加工、来件装配、补偿贸易的原材料、零件、制成品、设备等保税货物，在境内销售牟利的；",
        .relatedProvision, "第1项保税货物擅自境内销售牟利。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 154 "1.2"
          "（二）未经海关许可并且未补缴应缴税额，擅自将特定减税、免税进口的货物、物品，在境内销售牟利的。",
        .relatedProvision, "第2项特定减税、免税进口货物物品擅自境内销售牟利。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 19, "1"⟩,
          "刑法第一百五十四条规定的“保税货物”，是指经海关批准，未办理纳税手续进境，在境内储存、加工、装配后应予复运出境的货物，包括通过加工贸易、补偿贸易等方式进口的货物，以及在保税仓库、保税工厂、保税区或者免税商店内等储存、加工、寄售的货物。"⟩,
        .authoritativeInterpretation, "《法释〔2014〕10号》第19条明确保税仓库、保税工厂、保税区及免税商店储存加工寄售货物均属保税货物。"⟩]
     methods := [.literal, .systematic]
     conclusion := "未经海关许可且未补缴应缴税额而在境内擅自销售保税货物或特定减免税货物牟利，达第153条追诉标准的，一律按第153条走私普通货物、物品罪定罪处罚。"
     scopeNote := "已获海关许可、或已补缴应缴税额、或非境内销售牟利的，均不构成第154条后续走私犯罪。" },
   fun f =>
     match f.withoutCustomsPermission.and (f.unpaidPayableTax.and f.unauthorizedDomesticSaleForProfit) with
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)
     | .established =>
       match f.actor with
       | .naturalPerson =>
         match evaluateArt153NaturalPerson.expected
                 { smugglingOrdinaryGoodsCommitted := .established
                   evadedTaxFen := f.evadedTaxFen
                   aggravators := f.naturalAggravators
                   repeatHistory := f.naturalRepeatHistory } with
         | (st, some (tier, band)) => (st, some (.art153OrdinaryGoods, tier, band))
         | (st, none) => (st, none)
       | .unitActor =>
         match evaluateArt153Unit.expected
                 { unitSmugglingOrdinaryGoodsCommitted := .established
                   evadedTaxFen := f.evadedTaxFen } with
         | (st, some (tier, band)) => (st, some (.art153OrdinaryGoods, tier, band))
         | (st, none) => (st, none)⟩

/-- 定理 17（第154条 ×《法释〔2014〕10号》第19条：保税与特定减免税货物后续走私三重前提要件合取及向第153条自然人/单位转致充要定理）：
证明：(1) 已获海关许可、已补缴税款或非境内销售牟利任一成立即排除第154条入罪；
(2) 三要件齐备时精确转致第153条走私普通货物、物品罪，且忠实保留自然人 `10` 万元 vs 单位 `20` 万元门槛非对称（如偷逃税额 `15` 万元时自然人成罪而单位无罪）。 -/
theorem art154BondedAndTaxExemptUnauthorizedSale_fourConjunctiveGates_and_art153Route_iff :
    (∀ f : Art154BondedSaleFacts,
      (f.withoutCustomsPermission = .negated ∨
       f.unpaidPayableTax = .negated ∨
       f.unauthorizedDomesticSaleForProfit = .negated) →
        evaluateArt154BondedOrTaxExemptSale.expected f = (.negated, none)) ∧
    -- 偷逃税额 15 万元（15,000,000 分）：自然人擅自内销保税货物成罪（0..36个月+倍比罚金），单位擅自内销未达 20 万元无罪
    evaluateArt154BondedOrTaxExemptSale.expected
      { actor := .naturalPerson
        goodsKind := .bondedProcessingOrWarehouseGoods
        withoutCustomsPermission := .established
        unpaidPayableTax := .established
        unauthorizedDomesticSaleForProfit := .established
        evadedTaxFen := 15_000_000 } =
      (.established,
       some (.art153OrdinaryGoods, .tier1LargeTaxOrRepeatWithinYear,
             ⟨.upToThreeYearsOrDetention, .taxMultipleFineOneToFive, false, false,
              some (15_000_000, 75_000_000)⟩)) ∧
    evaluateArt154BondedOrTaxExemptSale.expected
      { actor := .unitActor
        goodsKind := .specificTaxReducedOrExemptGoods
        withoutCustomsPermission := .established
        unpaidPayableTax := .established
        unauthorizedDomesticSaleForProfit := .established
        evadedTaxFen := 15_000_000 } =
      (.negated, none) ∧
    evaluateArt154BondedOrTaxExemptSale.expected
      { actor := .unitActor
        goodsKind := .specificTaxReducedOrExemptGoods
        withoutCustomsPermission := .established
        unpaidPayableTax := .established
        unauthorizedDomesticSaleForProfit := .established
        evadedTaxFen := 20_000_000 } =
      (.established,
       some (.art153OrdinaryGoods, .tier1LargeTaxOrRepeatWithinYear,
             ⟨.upToThreeYearsOrDetention, .noPersonalPropertyPenalty, true, false, none⟩)) := by
  refine ⟨?_, rfl, rfl, rfl⟩
  rintro ⟨actor, kind, perm, tax, sale, fen, agg, rep⟩ hNeg
  rcases hNeg with rfl | rfl | rfl
  · rfl
  · cases perm <;> rfl
  · cases perm <;> cases tax <;> rfl

/-- 《刑法》第155条第（一）（二）项规定的两类间接准走私行为模态。 -/
@[legal_model, legal_non_action] inductive Art155IndirectModality where
  | directIllegalPurchaseFromSmuggler
  | inlandTerritorialWaterBoundaryTransportTrade
  deriving DecidableEq, Repr

@[legal_model] def art155IndirectModalities :
    LegalModel (List Art155IndirectModality) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 155 "1.1"
        "（一）直接向走私人非法收购国家禁止进口物品的，或者直接向走私人非法收购走私进口的其他货物、物品，数额较大的；"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 155 "1.2"
          "（二）在内海、领海、界河、界湖运输、收购、贩卖国家禁止进出口物品的，或者运输、收购、贩卖国家限制进出口货物、物品，数额较大，没有合法证明的。",
        .relatedProvision, "第155条第2项内海、领海、界河、界湖（含内河入海口水域）运输、收购、贩卖准走私。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第155条准走私包含直接向走私人非法收购（第1项）与在内海、领海、界河、界湖运输、收购、贩卖（第2项）两类行为方式。"
     scopeNote := "非直接向走私人（如二级以下境内转手买受）收购不适用第155条第1项，符合掩饰隐瞒犯罪所得罪要件的另依第312条。" },
   [.directIllegalPurchaseFromSmuggler, .inlandTerritorialWaterBoundaryTransportTrade]⟩

@[legal_model] def art155IndirectModalityTerms :
    LegalModel.EnumerationMapping art155IndirectModalities :=
  art155IndirectModalities.mapAtoms [
    ("直接向走私人非法收购", .directIllegalPurchaseFromSmuggler),
    ("内海、领海、界河、界湖", .inlandTerritorialWaterBoundaryTransportTrade)]

/-- 《刑法》第155条区分的两类标的属性：国家禁止进（出）口物品 vs 国家限制进出口或其他走私货物、物品。 -/
@[legal_model, legal_non_action] inductive Art155CargoControlStatus where
  | prohibitedContraband
  | restrictedOrOtherSmuggledCargo
  deriving DecidableEq, Repr

@[legal_model] def art155CargoControlStatuses :
    LegalModel (List Art155CargoControlStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 155 "1.2"
        "（二）在内海、领海、界河、界湖运输、收购、贩卖国家禁止进出口物品的，或者运输、收购、贩卖国家限制进出口货物、物品，数额较大，没有合法证明的。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 155 "1.1"
          "（一）直接向走私人非法收购国家禁止进口物品的，或者直接向走私人非法收购走私进口的其他货物、物品，数额较大的；",
        .relatedProvision, "第1项同样区分国家禁止进口物品与走私进口的其他货物、物品（须数额较大）。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第155条对国家禁止进（出）口物品不设“数额较大”或“没有合法证明”抗辩门槛，对限制进出口或其他货物物品则要求数额较大（水域情形并要求没有合法证明）。"
     scopeNote := "构成犯罪的具体数量数额标准依《法释〔2014〕10号》第20条按对应标的罪名条款核定。" },
   [.prohibitedContraband, .restrictedOrOtherSmuggledCargo]⟩

@[legal_model] def art155CargoControlStatusTerms :
    LegalModel.EnumerationMapping art155CargoControlStatuses :=
  art155CargoControlStatuses.mapAtoms [
    ("国家禁止进出口物品", .prohibitedContraband),
    ("国家限制进出口货物", .restrictedOrOtherSmuggledCargo)]

/-- 《刑法》第155条与《法释〔2014〕10号》第20条间接准走私案件事实输入。 -/
@[legal_model] structure Art155IndirectSmugglingFacts where
  modality : Art155IndirectModality
  cargoStatus : Art155CargoControlStatus
  targetCategoryCharge : SmugglingOffenceCharge
  actCommitted : FactStatus
  isDirectFromSmugglerOrInCoveredWaters : FactStatus
  reachesStatutoryCrimeThresholdOrLargeAmount : Bool
  lacksLegalCertificate : FactStatus := .established

/-- 《刑法》第155条联读《法释〔2014〕10号》第20条间接准走私定罪分流模型：
1. 第1项必须“直接向走私人”非法收购，第2项必须在“内海（含内河的入海口水域）、领海、界河、界湖”实施；
2. 第2项针对国家限制进出口货物、物品必须同时满足“数额较大”与“没有合法证明”（持有合法证明直接阻却第155条第2项入罪），而针对国家禁止进出口物品则无合法证明抗辩；
3. 构成犯罪的，依《法释〔2014〕10号》第20条第1款按货物物品种类分别依照刑法第151、152、153、347、350条定罪处罚。 -/
@[legal_model] def evaluateArt155IndirectSmuggling :
    LegalModel (Art155IndirectSmugglingFacts → FactStatus × Option SmugglingOffenceCharge) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 155 "1"
        "下列行为，以走私罪论处，依照本节的有关规定处罚："
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 155 "1.1"
          "（一）直接向走私人非法收购国家禁止进口物品的，或者直接向走私人非法收购走私进口的其他货物、物品，数额较大的；",
        .relatedProvision, "第1项直接向走私人非法收购。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 155 "1.2"
          "（二）在内海、领海、界河、界湖运输、收购、贩卖国家禁止进出口物品的，或者运输、收购、贩卖国家限制进出口货物、物品，数额较大，没有合法证明的。",
        .relatedProvision, "第2项内海领海界河界湖运输收购贩卖。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 347 "1"
          "走私、贩卖、运输、制造毒品，无论数量多少，都应当追究刑事责任，予以刑事处罚。",
        .relatedProvision, "间接走私标系毒品的转依第347条走私毒品罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 350 "1"
          "违反国家规定，非法生产、买卖、运输醋酸酐、乙醚、三氯甲烷或者其他用于制造毒品的原料、配剂，或者携带上述物品进出境，情节较重的，处三年以下有期徒刑、拘役或者管制，并处罚金；情节严重的，处三年以上七年以下有期徒刑，并处罚金；情节特别严重的，处七年以上有期徒刑，并处罚金或者没收财产。",
        .relatedProvision, "间接走私标系制毒物品的转依第350条走私制毒物品罪。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 20, "1"⟩,
          "直接向走私人非法收购走私进口的货物、物品，在内海、领海、界河、界湖运输、收购、贩卖国家禁止进出口的物品，或者没有合法证明，在内海、领海、界河、界湖运输、收购、贩卖国家限制进出口的货物、物品，构成犯罪的，应当按照走私货物、物品的种类，分别依照刑法第一百五十一条、第一百五十二条、第一百五十三条、第三百四十七条、第三百五十条的规定定罪处罚。"⟩,
        .authoritativeInterpretation, "《法释〔2014〕10号》第20条第1款确立按走私标的种类分流至第151、152、153、347、350条。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 20, "2"⟩,
          "刑法第一百五十五条第二项规定的“内海”，包括内河的入海口水域。"⟩,
        .authoritativeInterpretation, "第20条第2款明确“内海”涵盖内河的入海口水域。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第155条间接走私按直接收购或特定水域（含内河入海口水域）门槛、禁限属性与合法证明有无判定成立与否，并按标的种类精准分流至五类走私罪名。"
     scopeNote := "走私毒品依第347条第1款无论数量多少均追究刑事责任。" },
   fun f =>
     match f.actCommitted.and f.isDirectFromSmugglerOrInCoveredWaters with
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)
     | .established =>
       if !f.reachesStatutoryCrimeThresholdOrLargeAmount then
         (.negated, none)
       else
         match f.modality, f.cargoStatus with
         | .directIllegalPurchaseFromSmuggler, _ =>
           (.established, some f.targetCategoryCharge)
         | .inlandTerritorialWaterBoundaryTransportTrade, .prohibitedContraband =>
           (.established, some f.targetCategoryCharge)
         | .inlandTerritorialWaterBoundaryTransportTrade, .restrictedOrOtherSmuggledCargo =>
           match f.lacksLegalCertificate with
           | .negated => (.negated, none)
           | .undetermined => (.undetermined, none)
           | .established => (.established, some f.targetCategoryCharge)⟩

/-- 定理 18（第155条 ×《法释〔2014〕10号》第20条：直接向走私人收购门槛、内海入海口水域合法证明抗辩非对称及五罪名种类分流充要定理）：
证明：(1) 非直接向走私人收购或不在法定水域（含内河入海口）实施的一律排除第155条；
(2) 水域运输/收购/贩卖国家限制进出口货物时，持有合法证明（`lacksLegalCertificate = .negated`）直接出罪，而针对国家禁止进出口物品（如毒品、武器）则不受合法证明字段阻却；
(3) 成罪时按标的种类无损分流至第151、152、153、347、350条。 -/
theorem art155IndirectDeemedSmuggling_directPurchase_vs_maritime_and_categoryRouting_iff :
    (∀ f : Art155IndirectSmugglingFacts,
      f.isDirectFromSmugglerOrInCoveredWaters = .negated →
        evaluateArt155IndirectSmuggling.expected f = (.negated, none)) ∧
    -- 水域运输限制进出口货物：无合法证明成罪，有合法证明出罪；水域运输禁止进出口物品（如毒品第347条、制毒物品第350条）：直通成罪
    (∀ charge : SmugglingOffenceCharge,
      evaluateArt155IndirectSmuggling.expected
        { modality := .inlandTerritorialWaterBoundaryTransportTrade
          cargoStatus := .restrictedOrOtherSmuggledCargo
          targetCategoryCharge := charge
          actCommitted := .established
          isDirectFromSmugglerOrInCoveredWaters := .established
          reachesStatutoryCrimeThresholdOrLargeAmount := true
          lacksLegalCertificate := .negated } = (.negated, none) ∧
      evaluateArt155IndirectSmuggling.expected
        { modality := .inlandTerritorialWaterBoundaryTransportTrade
          cargoStatus := .restrictedOrOtherSmuggledCargo
          targetCategoryCharge := charge
          actCommitted := .established
          isDirectFromSmugglerOrInCoveredWaters := .established
          reachesStatutoryCrimeThresholdOrLargeAmount := true
          lacksLegalCertificate := .established } = (.established, some charge) ∧
      evaluateArt155IndirectSmuggling.expected
        { modality := .inlandTerritorialWaterBoundaryTransportTrade
          cargoStatus := .prohibitedContraband
          targetCategoryCharge := charge
          actCommitted := .established
          isDirectFromSmugglerOrInCoveredWaters := .established
          reachesStatutoryCrimeThresholdOrLargeAmount := true
          lacksLegalCertificate := .negated } = (.established, some charge)) ∧
    evaluateArt155IndirectSmuggling.expected
      { modality := .directIllegalPurchaseFromSmuggler
        cargoStatus := .prohibitedContraband
        targetCategoryCharge := .art347SmugglingNarcotics
        actCommitted := .established
        isDirectFromSmugglerOrInCoveredWaters := .established
        reachesStatutoryCrimeThresholdOrLargeAmount := true } =
      (.established, some .art347SmugglingNarcotics) ∧
    evaluateArt155IndirectSmuggling.expected
      { modality := .directIllegalPurchaseFromSmuggler
        cargoStatus := .prohibitedContraband
        targetCategoryCharge := .art350SmugglingPrecursors
        actCommitted := .established
        isDirectFromSmugglerOrInCoveredWaters := .established
        reachesStatutoryCrimeThresholdOrLargeAmount := true } =
      (.established, some .art350SmugglingPrecursors) := by
  refine ⟨?_, fun _ => ⟨rfl, rfl, rfl⟩, rfl, rfl⟩
  rintro ⟨mod, st, ch, act, dir, lg, cert⟩ rfl
  cases act <;> rfl

/-- 《法释〔2014〕10号》第21条第1至3款界分的国家限制进出口货物、物品三类许可证状态。 -/
@[legal_model, legal_non_action] inductive RestrictedLicenseStatus where
  | unlicensedImportExport
  | rentedBorrowedOrPurchasedOthersLicense
  | validOwnLicenseExceedingQuota
  deriving DecidableEq, Repr

@[legal_model] def restrictedLicenseStatuses :
    LegalModel (List RestrictedLicenseStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
        "2014-09-10", 21, "1"⟩,
        "未经许可进出口国家限制进出口的货物、物品，构成犯罪的，应当依照刑法第一百五十一条、第一百五十二条的规定，以走私国家禁止进出口的货物、物品罪等罪名定罪处罚；偷逃应缴税额，同时又构成走私普通货物、物品罪的，依照处罚较重的规定定罪处罚。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 21, "2"⟩,
          "取得许可，但超过许可数量进出口国家限制进出口的货物、物品，构成犯罪的，依照刑法第一百五十三条的规定，以走私普通货物、物品罪定罪处罚。"⟩,
        .relatedProvision, "第21条第2款：合法取得本人许可证但超过许可数量的，专按第153条走私普通货物、物品罪定罪处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 21, "3"⟩,
          "租用、借用或者使用购买的他人许可证，进出口国家限制进出口的货物、物品的，适用本条第一款的规定定罪处罚。"⟩,
        .relatedProvision, "第21条第3款：租用、借用或者使用购买的他人许可证等同于第1款未经许可。"⟩]
     methods := [.literal, .systematic]
     conclusion := "国家限制进出口货物在许可证维度严格区分未经许可、租用借用购买他人许可证（二者同视，择一重处断）与合法取得许可但超过许可数量（专归第153条）三类情形。"
     scopeNote := "限制进口可用作原料的废物在无证或借证情形下对应第152条第2款走私废物罪，其他限制进出口货物对应第151条第3款。" },
   [.unlicensedImportExport,
    .rentedBorrowedOrPurchasedOthersLicense,
    .validOwnLicenseExceedingQuota]⟩

@[legal_model] def restrictedLicenseStatusTerms :
    LegalModel.EnumerationMapping restrictedLicenseStatuses :=
  restrictedLicenseStatuses.mapAtoms [
    ("未经许可进出口", .unlicensedImportExport),
    ("租用、借用或者使用购买的", .rentedBorrowedOrPurchasedOthersLicense),
    ("超过许可数量", .validOwnLicenseExceedingQuota)]

/-- 《法释〔2014〕10号》第21条国家限制进出口货物许可证违规与超量分流输入结构。 -/
@[legal_model] structure Art21RestrictedLicenseFacts where
  licenseStatus : RestrictedLicenseStatus
  prohibitedOrWasteTargetCharge : SmugglingOffenceCharge := .art151Para3ProhibitedGoodsAndPlants
  reachesArt151Or152Threshold : Bool
  reachesArt153TaxThreshold : Bool
  art153PunishmentIsHeavier : Bool

/-- 《法释〔2014〕10号》第21条第1至3款定罪分流模型：
无证或租用/借用/购买他人许可证的，依第151/152条定罪，同时构成第153条时择一重罪处断；
合法取得本人许可证仅超过许可数量的，**一律依照第153条走私普通货物、物品罪定罪处罚**（不适用第151/152条）。 -/
@[legal_model] def routeArt21RestrictedGoodsLicense :
    LegalModel (Art21RestrictedLicenseFacts → Option SmugglingOffenceCharge) :=
  ⟨{ source := ⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
        "2014-09-10", 21, "1"⟩,
        "未经许可进出口国家限制进出口的货物、物品，构成犯罪的，应当依照刑法第一百五十一条、第一百五十二条的规定，以走私国家禁止进出口的货物、物品罪等罪名定罪处罚；偷逃应缴税额，同时又构成走私普通货物、物品罪的，依照处罚较重的规定定罪处罚。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 21, "2"⟩,
          "取得许可，但超过许可数量进出口国家限制进出口的货物、物品，构成犯罪的，依照刑法第一百五十三条的规定，以走私普通货物、物品罪定罪处罚。"⟩,
        .relatedProvision, "取得许可但超过许可数量的专按第153条定罪。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 21, "3"⟩,
          "租用、借用或者使用购买的他人许可证，进出口国家限制进出口的货物、物品的，适用本条第一款的规定定罪处罚。"⟩,
        .relatedProvision, "租用、借用或使用购买的他人许可证适用第1款。"⟩]
     methods := [.literal, .systematic]
     conclusion := "无证与借证/买证同归第21条第1款择一重机制；唯独持有本人合法许可证超量进出口排除第151/152条而专归第153条。"
     scopeNote := "若超许可数量部分偷逃应缴税额未达第153条追诉标准，则不构成走私犯罪。" },
   fun f =>
     match f.licenseStatus with
     | .validOwnLicenseExceedingQuota =>
       if f.reachesArt153TaxThreshold then some .art153OrdinaryGoods else none
     | .unlicensedImportExport | .rentedBorrowedOrPurchasedOthersLicense =>
       if f.reachesArt151Or152Threshold && f.reachesArt153TaxThreshold then
         if f.art153PunishmentIsHeavier then some .art153OrdinaryGoods
         else some f.prohibitedOrWasteTargetCharge
       else if f.reachesArt151Or152Threshold then
         some f.prohibitedOrWasteTargetCharge
       else if f.reachesArt153TaxThreshold then
         some .art153OrdinaryGoods
       else
         none⟩

/-- 定理 19（《法释〔2014〕10号》第21条：无证/租借买证择一重 vs 持证超量专归第153条的许可证边界非对称定理）：
证明：(1) 租用、借用或购买他人许可证与完全无证在全参数域上法律效果恒等；
(2) 在同时达到第151/152条吨位标准与第153条税额标准且第151/152条处刑更重（或未达第153条税额标准仅达第151/152条标准）时，
无证/借证定第151/152条重罪，而合法持证超量定第153条（或因税额未达标而出罪），呈现严格非对称分流。 -/
theorem fashi2014_10_art21RestrictedGoodsLicense_unlicensedBorrowed_vs_overQuota_asymmetry :
    (∀ f : Art21RestrictedLicenseFacts,
      routeArt21RestrictedGoodsLicense.expected { f with licenseStatus := .rentedBorrowedOrPurchasedOthersLicense } =
        routeArt21RestrictedGoodsLicense.expected { f with licenseStatus := .unlicensedImportExport }) ∧
    (∀ f : Art21RestrictedLicenseFacts,
      f.licenseStatus = .validOwnLicenseExceedingQuota →
        routeArt21RestrictedGoodsLicense.expected f =
          (if f.reachesArt153TaxThreshold then some .art153OrdinaryGoods else none)) ∧
    -- 典型分歧1：达第151条第3款吨位标准且第151条第3款处刑更重 -> 借证定第151条第3款，持证超量仍专定第153条
    routeArt21RestrictedGoodsLicense.expected
      { licenseStatus := .rentedBorrowedOrPurchasedOthersLicense
        prohibitedOrWasteTargetCharge := .art151Para3ProhibitedGoodsAndPlants
        reachesArt151Or152Threshold := true
        reachesArt153TaxThreshold := true
        art153PunishmentIsHeavier := false } =
      some .art151Para3ProhibitedGoodsAndPlants ∧
    routeArt21RestrictedGoodsLicense.expected
      { licenseStatus := .validOwnLicenseExceedingQuota
        prohibitedOrWasteTargetCharge := .art151Para3ProhibitedGoodsAndPlants
        reachesArt151Or152Threshold := true
        reachesArt153TaxThreshold := true
        art153PunishmentIsHeavier := false } =
      some .art153OrdinaryGoods ∧
    -- 典型分歧2：达第152条第2款吨位标准但偷逃税额未达第153条标准 -> 无证定走私废物罪，持证超量因未达税额门槛而出罪
    routeArt21RestrictedGoodsLicense.expected
      { licenseStatus := .unlicensedImportExport
        prohibitedOrWasteTargetCharge := .art152Para2Waste
        reachesArt151Or152Threshold := true
        reachesArt153TaxThreshold := false
        art153PunishmentIsHeavier := false } =
      some .art152Para2Waste ∧
    routeArt21RestrictedGoodsLicense.expected
      { licenseStatus := .validOwnLicenseExceedingQuota
        prohibitedOrWasteTargetCharge := .art152Para2Waste
        reachesArt151Or152Threshold := true
        reachesArt153TaxThreshold := false
        art153PunishmentIsHeavier := false } =
      none := by
  refine ⟨fun _ => rfl, ?_, rfl, rfl, rfl, rfl⟩
  rintro ⟨st, ch, r151, r153, hHeavy⟩ rfl
  rfl

/-- 《法释〔2014〕10号》第23条第（一）（二）（三）项规定的三类走私犯罪既遂认定节点。 -/
@[legal_model, legal_non_action] inductive SmugglingConsummationTrigger where
  | seizedAtCustomsSupervisionSite
  | falseDeclarationCompleted
  | bondedOrExemptDomesticSaleOrWriteOffCompleted
  deriving DecidableEq, Repr

@[legal_model] def smugglingConsummationTriggers :
    LegalModel (List SmugglingConsummationTrigger) :=
  ⟨{ source := ⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
        "2014-09-10", 23, "1"⟩,
        "实施走私犯罪，具有下列情形之一的，应当认定为犯罪既遂：\n（一）在海关监管现场被查获的；\n（二）以虚假申报方式走私，申报行为实施完毕的；\n（三）以保税货物或者特定减税、免税进口的货物、物品为对象走私，在境内销售的，或者申请核销行为实施完毕的。"⟩
     methods := [.literal]
     conclusion := "《法释〔2014〕10号》第23条明定海关监管现场被查获、虚假申报行为实施完毕、保税或特定减免税货物境内销售或申请核销实施完毕三类走私既遂标准。"
     scopeNote := "设关地闯关在监管现场查获即告既遂，无需货物实际越出海关监管区。" },
   [.seizedAtCustomsSupervisionSite,
    .falseDeclarationCompleted,
    .bondedOrExemptDomesticSaleOrWriteOffCompleted]⟩

@[legal_model] def smugglingConsummationTriggerTerms :
    LegalModel.EnumerationMapping smugglingConsummationTriggers :=
  smugglingConsummationTriggers.mapAtoms [
    ("海关监管现场被查获", .seizedAtCustomsSupervisionSite),
    ("申报行为实施完毕", .falseDeclarationCompleted),
    ("申请核销行为实施完毕", .bondedOrExemptDomesticSaleOrWriteOffCompleted)]

/-- 《法释〔2014〕10号》第22条藏匿走私与第23条既遂、第25条新旧解释适用综合核验模型：
输入 `(外层货物构成罪名?, 夹藏违禁品构成罪名?, 已触发既遂节点列表)`，返回 `(应认定罪名列表, 是否实行数罪并罚, 是否构成犯罪既遂)`。 -/
@[legal_model] def evaluateArt22ConcealedAndArt23Consummation :
    LegalModel (Option SmugglingOffenceCharge → Option SmugglingOffenceCharge → List SmugglingConsummationTrigger →
      List SmugglingOffenceCharge × Bool × Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
        "2014-09-10", 22, "1"⟩,
        "在走私的货物、物品中藏匿刑法第一百五十一条、第一百五十二条、第三百四十七条、第三百五十条规定的货物、物品，构成犯罪的，以实际走私的货物、物品定罪处罚；构成数罪的，实行数罪并罚。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 23, "1"⟩,
          "实施走私犯罪，具有下列情形之一的，应当认定为犯罪既遂：\n（一）在海关监管现场被查获的；\n（二）以虚假申报方式走私，申报行为实施完毕的；\n（三）以保税货物或者特定减税、免税进口的货物、物品为对象走私，在境内销售的，或者申请核销行为实施完毕的。"⟩,
        .relatedProvision, "第23条三类走私犯罪既遂时点。"⟩,
       ⟨⟨⟨.pending "fashi_2014_10" "最高人民法院、最高人民检察院关于办理走私刑事案件适用法律若干问题的解释",
          "2014-09-10", 25, "1"⟩,
          "本解释发布实施后，《最高人民法院关于审理走私刑事案件具体应用法律若干问题的解释》（法释〔2000〕30号）、《最高人民法院关于审理走私刑事案件具体应用法律若干问题的解释（二）》(法释〔2006〕9号)同时废止。之前发布的司法解释与本解释不一致的，以本解释为准。"⟩,
        .relatedProvision, "第25条废止法释〔2000〕30号与法释〔2006〕9号并确立本解释优先适用效力。"⟩]
     methods := [.literal, .systematic]
     conclusion := "货物中夹藏违禁品时按实际构成犯罪的走私标的定罪，外层货物与夹藏违禁品分别构成不同走私罪名时实行数罪并罚；满足任一第23条节点即认定既遂。"
     scopeNote := "若外层货物与夹藏物同属同一具体罪名，则于同一罪名内合并评价，不作重复数罪并罚。" },
   fun outer? concealed? triggers =>
     let consummated := !triggers.isEmpty
     match outer?, concealed? with
     | none, none => ([], false, false)
     | some c1, none => ([c1], false, consummated)
     | none, some c2 => ([c2], false, consummated)
     | some c1, some c2 =>
       if c1 == c2 then ([c1], false, consummated)
       else ([c1, c2], true, consummated)⟩

/-- 定理 20（《法释〔2014〕10号》第22条夹藏违禁品实走私定罪/异罪并罚与第23条三类既遂节点充要定理）：
证明：(1) 外层普通货物未达入罪税额而夹藏武器或毒品达标时，直接以实际夹藏违禁品定一罪（不并罚）；
(2) 外层普通货物已达第153条标准且夹藏武器/毒品同时构成第151条/第347条异种罪名时，强制实行数罪并罚；
(3) 既遂标志为 `true` 当且仅当至少成立一项已确立走私罪名且触发第23条三项节点之一。 -/
theorem fashi2014_10_art22ConcealedContraband_and_art23ConsummationModes_iff :
    evaluateArt22ConcealedAndArt23Consummation.expected
      none (some .art151Para1WeaponsAmmoNuclearCounterfeit) [.seizedAtCustomsSupervisionSite] =
      ([.art151Para1WeaponsAmmoNuclearCounterfeit], false, true) ∧
    evaluateArt22ConcealedAndArt23Consummation.expected
      (some .art153OrdinaryGoods) (some .art347SmugglingNarcotics) [.falseDeclarationCompleted] =
      ([.art153OrdinaryGoods, .art347SmugglingNarcotics], true, true) ∧
    evaluateArt22ConcealedAndArt23Consummation.expected
      (some .art153OrdinaryGoods) (some .art153OrdinaryGoods)
      [.bondedOrExemptDomesticSaleOrWriteOffCompleted] =
      ([.art153OrdinaryGoods], false, true) ∧
    (∀ o? c? trigs,
      (evaluateArt22ConcealedAndArt23Consummation.expected o? c? trigs).2.1 = true ↔
        ∃ c1 c2, o? = some c1 ∧ c? = some c2 ∧ c1 ≠ c2) ∧
    (∀ o? c? trigs,
      (evaluateArt22ConcealedAndArt23Consummation.expected o? c? trigs).2.2 = true ↔
        (o?.isSome ∨ c?.isSome) ∧ trigs ≠ []) := by
  refine ⟨rfl, rfl, rfl, ?_, ?_⟩
  · intro o? c? trigs
    cases o? with
    | none => cases c? <;> simp [evaluateArt22ConcealedAndArt23Consummation]
    | some c1 =>
      cases c? with
      | none => simp [evaluateArt22ConcealedAndArt23Consummation]
      | some c2 =>
        by_cases hEq : c1 = c2
        · subst hEq; simp [evaluateArt22ConcealedAndArt23Consummation]
        · simp [evaluateArt22ConcealedAndArt23Consummation, hEq]
  · intro o? c? trigs
    cases o? with
    | none => cases c? <;> cases trigs <;> simp [evaluateArt22ConcealedAndArt23Consummation]
    | some c1 =>
      cases c? with
      | none => cases trigs <;> simp [evaluateArt22ConcealedAndArt23Consummation]
      | some c2 =>
        cases trigs <;> by_cases hEq : c1 = c2 <;>
          simp [evaluateArt22ConcealedAndArt23Consummation, hEq]

/-- 《刑法》第156条通谋帮助走私的两大类法定便利模态（资金票证类 vs 物流仓储类）。 -/
@[legal_model, legal_non_action] inductive Art156AssistanceModality where
  | loansFundsAccountsInvoicesOrCertificates
  | transportStorageMailingOrOtherConvenience
  deriving DecidableEq, Repr

@[legal_model] def art156AssistanceModalities :
    LegalModel (List Art156AssistanceModality) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 156 "1"
        "与走私罪犯通谋，为其提供贷款、资金、帐号、发票、证明，或者为其提供运输、保管、邮寄或者其他方便的，以走私罪的共犯论处。"
     methods := [.literal]
     conclusion := "第156条将提供贷款、资金、帐号、发票、证明以及提供运输、保管、邮寄或者其他方便两类帮助行为在通谋前提下统一拟制/确认为走私罪共犯。"
     scopeNote := "事前或事中无走私通谋仅事后窝藏、转移、收购、代为销售走私赃物的，不构成走私罪共犯。" },
   [.loansFundsAccountsInvoicesOrCertificates,
    .transportStorageMailingOrOtherConvenience]⟩

@[legal_model] def art156AssistanceModalityTerms :
    LegalModel.EnumerationMapping art156AssistanceModalities :=
  art156AssistanceModalities.mapAtoms [
    ("贷款、资金、帐号", .loansFundsAccountsInvoicesOrCertificates),
    ("运输、保管、邮寄", .transportStorageMailingOrOtherConvenience)]

/-- 《刑法》第156条与走私罪犯通谋提供帮助案件事实输入。 -/
@[legal_model] structure Art156AccompliceFacts where
  modality : Art156AssistanceModality
  principalSmugglingCharge : SmugglingOffenceCharge
  principalCrimeEstablished : FactStatus
  conspiredWithSmuggler : FactStatus
  assistanceProvided : FactStatus

/-- 《刑法》第156条走私罪共犯判定模型：唯在正犯走私成罪、与走私罪犯通谋、且实际提供法定帮助三者同时确证时，按正犯所犯走私罪名的共犯论处。 -/
@[legal_model] def evaluateArt156SmugglingAccomplice :
    LegalModel (Art156AccompliceFacts → FactStatus × Option SmugglingOffenceCharge) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 156 "1"
        "与走私罪犯通谋，为其提供贷款、资金、帐号、发票、证明，或者为其提供运输、保管、邮寄或者其他方便的，以走私罪的共犯论处。"
     methods := [.literal]
     conclusion := "以与走私罪犯通谋为必要主观联络门槛，成立时按走私正犯对应罪名的共同犯罪追究刑事责任。"
     scopeNote := "通谋事实待查明（`.undetermined`）时保留三值未决状态。" },
   fun f =>
     match f.principalCrimeEstablished.and (f.conspiredWithSmuggler.and f.assistanceProvided) with
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)
     | .established => (.established, some f.principalSmugglingCharge)⟩

/-- 定理 21（第156条走私共犯“通谋”充要门槛与无通谋事后帮助排除定理）：
对任意帮助模态与正犯罪名，证明成立第156条走私罪共犯当且仅当正犯走私成罪、存在通谋且实施帮助；无通谋时即便提供了资金、账号或运输保管亦严格排除第156条共犯归责。 -/
theorem art156ConspiracyAssistance_accompliceGate_vs_nonConspiracyExclusion_iff :
    (∀ f : Art156AccompliceFacts,
      evaluateArt156SmugglingAccomplice.expected f =
        (.established, some f.principalSmugglingCharge) ↔
        f.principalCrimeEstablished = .established ∧
        f.conspiredWithSmuggler = .established ∧
        f.assistanceProvided = .established) ∧
    (∀ f : Art156AccompliceFacts,
      f.conspiredWithSmuggler = .negated →
        evaluateArt156SmugglingAccomplice.expected f = (.negated, none)) := by
  refine ⟨?_, ?_⟩
  · rintro ⟨mod, ch, pr, co, as⟩
    cases pr <;> cases co <;> cases as <;> simp [evaluateArt156SmugglingAccomplice, FactStatus.and]
  · rintro ⟨mod, ch, pr, co, as⟩ rfl
    cases pr <;> cases as <;> rfl

/-- 《刑法》第157条第2款转致并罚的第277条妨害公务/袭警三档对象与暴力程度分级（第277条第1款一般阻碍国家机关工作人员执行职务 vs 第5款袭警基本档与严重危及人身安全加重档）。 -/
@[legal_model, legal_non_action] inductive Art277AntiSmugglingObstructionKind where
  | art277Para1GeneralObstruction
  | art277Para5PoliceAssaultBasic
  | art277Para5PoliceAssaultSevereEndangerment
  deriving DecidableEq, Repr

@[legal_model] def art277AntiSmugglingObstructionKinds :
    LegalModel (List Art277AntiSmugglingObstructionKind) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 277 "1"
        "以暴力、威胁方法阻碍国家机关工作人员依法执行职务的，处三年以下有期徒刑、拘役、管制或者罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 277 "5"
          "暴力袭击正在依法执行职务的人民警察的，处三年以下有期徒刑、拘役或者管制；使用枪支、管制刀具，或者以驾驶机动车撞击等手段，严重危及其人身安全的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "暴力抗拒缉私系针对正在依法执行职务的缉私人民警察实施暴力袭击的，适用第277条第5款两档法定刑（0..36个月或36..84个月）。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第157条第2款抗拒缉私所并罚的第277条之罪区分第1款一般妨害公务（0..36个月或罚金）、第5款暴力袭警基本档（0..36个月，无单处罚金）与使用枪支管制刀具或驾车撞击严重危及人身安全档（36..84个月）。"
     scopeNote := "仅以威胁方法阻碍缉私人民警察而未实施暴力袭击的，仍归第277条第1款。" },
   [.art277Para1GeneralObstruction,
    .art277Para5PoliceAssaultBasic,
    .art277Para5PoliceAssaultSevereEndangerment]⟩

@[legal_model] def art277AntiSmugglingObstructionKindTerms :
    LegalModel.EnumerationMapping art277AntiSmugglingObstructionKinds :=
  art277AntiSmugglingObstructionKinds.mapAtoms [
    ("阻碍国家机关工作人员", .art277Para1GeneralObstruction),
    ("暴力袭击正在依法执行职务", .art277Para5PoliceAssaultBasic),
    ("严重危及其人身安全", .art277Para5PoliceAssaultSevereEndangerment)]

/-- 《刑法》第157条第1款与第2款处断结果结构：精确记录走私主罪名、走私主法定刑（含是否升格从重）、并罚的第277条罪档（如有）、认定罪数与是否实行数罪并罚。 -/
@[legal_model] structure Art157DispositionOutcome where
  primarySmugglingCharge : SmugglingOffenceCharge
  primarySmugglingBand : SmugglingSentenceBand
  secondaryArt277Outcome : Option (Art277AntiSmugglingObstructionKind × SmugglingCustodialTier)
  crimeCount : Nat
  cumulativePunishment : Bool
  deriving DecidableEq, Repr

/-- 《刑法》第157条武装掩护走私与暴力、威胁抗拒缉私案件事实输入。 -/
@[legal_model] structure Art157EnforcementEncounterFacts where
  baseSmugglingCommitted : FactStatus
  baseCharge : SmugglingOffenceCharge
  baseBand : SmugglingSentenceBand
  armedEscort : FactStatus
  armedEscortArt151Tier : ContrabandThreeTierSeverity := .basicPlot
  violentOrThreateningResistance : FactStatus
  resistanceKind : Art277AntiSmugglingObstructionKind := .art277Para1GeneralObstruction

/-- 《刑法》第157条第1款（武装掩护走私）与第2款（暴力、威胁抗拒缉私）联合处断模型：
1. **第157条第1款（单罪升格从重）**：“武装掩护走私的，依照本法第一百五十一条第一款的规定从重处罚”——不实行数罪并罚（单触本款时 `crimeCount = 1`），
   即便底层走私标的仅系第153条普通货物、第151条第3款珍稀植物或第152条第2款废物，亦一律将走私本罪**升格为第151条第1款之法定刑并标记 `heavierWithinBand = true`**；
2. **第157条第2款（双罪强制并罚）**：“以暴力、威胁方法抗拒缉私的，以走私罪和本法第二百七十七条规定的阻碍国家机关工作人员依法执行职务罪，依照数罪并罚的规定处罚”——
   **保留底层走私本罪罪名与刑档**（绝不将普通货物走私升格为第151条第1款），但强制叠加第277条罪名实行**数罪并罚**（`crimeCount = 2, cumulativePunishment = true`）；
3. 若同时实施武装掩护走私与暴力抗拒缉私，则走私本罪依第1款升格为第151条第1款从重处罚，并再依第2款与第277条实行数罪并罚。 -/
@[legal_model] def evaluateArt157ArmedEscortAndViolentResistance :
    LegalModel (Art157EnforcementEncounterFacts → FactStatus × Option Art157DispositionOutcome) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 157 "1"
        "武装掩护走私的，依照本法第一百五十一条第一款的规定从重处罚。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 157 "2"
          "以暴力、威胁方法抗拒缉私的，以走私罪和本法第二百七十七条规定的阻碍国家机关工作人员依法执行职务罪，依照数罪并罚的规定处罚。",
        .relatedProvision, "第157条第2款暴力、威胁抗拒缉私与第277条实行数罪并罚。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 151 "1"
          "走私武器、弹药、核材料或者伪造的货币的，处七年以上有期徒刑，并处罚金或者没收财产；情节特别严重的，处无期徒刑，并处没收财产；情节较轻的，处三年以上七年以下有期徒刑，并处罚金。",
        .relatedProvision, "武装掩护走私转致适用第151条第1款法定刑并从重处罚。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 277 "1"
          "以暴力、威胁方法阻碍国家机关工作人员依法执行职务的，处三年以下有期徒刑、拘役、管制或者罚金。",
        .relatedProvision, "抗拒缉私并罚之第277条第1款妨害公务罪基础刑档。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 277 "5"
          "暴力袭击正在依法执行职务的人民警察的，处三年以下有期徒刑、拘役或者管制；使用枪支、管制刀具，或者以驾驶机动车撞击等手段，严重危及其人身安全的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "暴力袭击正在依法执行缉私职务的人民警察时对应第277条第5款两档法定刑。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第157条第1款采取“单罪吸收+跨条升格至第151条第1款从重”立法技术，第157条第2款采取“保留原走私罪+叠加第277条数罪并罚”立法技术，二者在罪数、主罪名与法定刑结构上严格对偶。"
     scopeNote := "若武装掩护走私毒品则同时受第347条第2款第3项特别法优先规制；本节各走私罪一律依第157条第1款升格第151条第1款。" },
   fun f =>
     match f.baseSmugglingCommitted with
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)
     | .established =>
       match f.armedEscort, f.violentOrThreateningResistance with
       | .undetermined, _ => (.undetermined, none)
       | _, .undetermined => (.undetermined, none)
       | armed, resist =>
         let (smugCharge, smugBand) :=
           if armed == .established then
             let elevatedBand : SmugglingSentenceBand :=
               match f.armedEscortArt151Tier with
               | .minorPlot =>
                 { custodial := .threeToSevenYearsFixedTerm
                   personalProperty := .concurrentFine
                   unitFineRequired := f.baseBand.unitFineRequired
                   heavierWithinBand := true }
               | .basicPlot =>
                 { custodial := .sevenToFifteenYearsFixedTerm
                   personalProperty := .concurrentFineOrConfiscation
                   unitFineRequired := f.baseBand.unitFineRequired
                   heavierWithinBand := true }
               | .aggravatedTopPlot =>
                 { custodial := .lifeImprisonmentOnly
                   personalProperty := .mandatoryConfiscation
                   unitFineRequired := f.baseBand.unitFineRequired
                   heavierWithinBand := true }
             (.art151Para1WeaponsAmmoNuclearCounterfeit, elevatedBand)
           else
             (f.baseCharge, f.baseBand)
         if resist == .established then
           let art277Tier : SmugglingCustodialTier :=
             match f.resistanceKind with
             | .art277Para1GeneralObstruction => .upToThreeYearsSurveillanceOrFine
             | .art277Para5PoliceAssaultBasic => .upToThreeYearsDetentionOrSurveillance
             | .art277Para5PoliceAssaultSevereEndangerment => .threeToSevenYearsFixedTerm
           (.established,
            some { primarySmugglingCharge := smugCharge
                   primarySmugglingBand := smugBand
                   secondaryArt277Outcome := some (f.resistanceKind, art277Tier)
                   crimeCount := 2
                   cumulativePunishment := true })
         else
           (.established,
            some { primarySmugglingCharge := smugCharge
                   primarySmugglingBand := smugBand
                   secondaryArt277Outcome := none
                   crimeCount := 1
                   cumulativePunishment := false })⟩

/-- 定理 22（第157条第1款武装掩护走私：单罪升格至第151条第1款从重处罚充要定理）：
证明对任意底层走私罪名（即使底层仅系第153条第一档 `0..36` 个月普通货物走私），只要实施武装掩护走私且无暴力抗拒缉私，
处断结果恒为**单一罪名**（`crimeCount = 1, cumulativePunishment = false`），且走私主罪名一律升格为第151条第1款并强制 `heavierWithinBand = true`。 -/
theorem art157Para1ArmedEscort_singleCrimeElevation_to_art151Para1Heavy_iff :
    (∀ f : Art157EnforcementEncounterFacts,
      f.baseSmugglingCommitted = .established →
      f.armedEscort = .established →
      f.violentOrThreateningResistance = .negated →
      ∃ out,
        evaluateArt157ArmedEscortAndViolentResistance.expected f = (.established, some out) ∧
        out.primarySmugglingCharge = .art151Para1WeaponsAmmoNuclearCounterfeit ∧
        out.primarySmugglingBand.heavierWithinBand = true ∧
        out.secondaryArt277Outcome = none ∧
        out.crimeCount = 1 ∧
        out.cumulativePunishment = false) ∧
    -- 普通货物第一档（0..36个月）一旦武装掩护（基本档），主刑立即跃升至 84..180 个月并从重处罚
    evaluateArt157ArmedEscortAndViolentResistance.expected
      { baseSmugglingCommitted := .established
        baseCharge := .art153OrdinaryGoods
        baseBand := ⟨.upToThreeYearsOrDetention, .taxMultipleFineOneToFive, false, false, some (10_000_000, 50_000_000)⟩
        armedEscort := .established
        armedEscortArt151Tier := .basicPlot
        violentOrThreateningResistance := .negated } =
      (.established,
       some { primarySmugglingCharge := .art151Para1WeaponsAmmoNuclearCounterfeit
              primarySmugglingBand := ⟨.sevenToFifteenYearsFixedTerm, .concurrentFineOrConfiscation, false, true, none⟩
              secondaryArt277Outcome := none
              crimeCount := 1
              cumulativePunishment := false }) := by
  refine ⟨?_, rfl⟩
  rintro ⟨bc, ch, bb, ae, tier, vr, rk⟩ rfl rfl rfl
  cases tier <;>
    exact ⟨_, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- 定理 23（第157条第2款暴力、威胁抗拒缉私：保留原走私罪名并与第277条三档妨害公务/袭警强制数罪并罚充要定理）：
证明对任意底层走私罪名与刑档，在无武装掩护而以暴力、威胁方法抗拒缉私时：
(1) 原走私罪名与原走私法定刑**毫发不改**（绝不越权升格为第151条第1款）；
(2) 罪数恒为 `2` 且 `cumulativePunishment = true`，并根据对象与手段精确叠加第277条第1款（`0..36` 个月或罚金）或第277条第5款袭警两档（`0..36` 或 `36..84` 个月）。 -/
theorem art157Para2ViolentResistance_mandatoryCumulativePunishment_with_art277_iff :
    (∀ f : Art157EnforcementEncounterFacts,
      f.baseSmugglingCommitted = .established →
      f.armedEscort = .negated →
      f.violentOrThreateningResistance = .established →
      ∃ tier277,
        evaluateArt157ArmedEscortAndViolentResistance.expected f =
          (.established,
           some { primarySmugglingCharge := f.baseCharge
                  primarySmugglingBand := f.baseBand
                  secondaryArt277Outcome := some (f.resistanceKind, tier277)
                  crimeCount := 2
                  cumulativePunishment := true })) ∧
    evaluateArt157ArmedEscortAndViolentResistance.expected
      { baseSmugglingCommitted := .established
        baseCharge := .art153OrdinaryGoods
        baseBand := ⟨.upToThreeYearsOrDetention, .taxMultipleFineOneToFive, false, false, some (15_000_000, 75_000_000)⟩
        armedEscort := .negated
        violentOrThreateningResistance := .established
        resistanceKind := .art277Para5PoliceAssaultSevereEndangerment } =
      (.established,
       some { primarySmugglingCharge := .art153OrdinaryGoods
              primarySmugglingBand := ⟨.upToThreeYearsOrDetention, .taxMultipleFineOneToFive, false, false,
                                       some (15_000_000, 75_000_000)⟩
              secondaryArt277Outcome := some (.art277Para5PoliceAssaultSevereEndangerment, .threeToSevenYearsFixedTerm)
              crimeCount := 2
              cumulativePunishment := true }) := by
  refine ⟨?_, rfl⟩
  rintro ⟨bc, ch, bb, ae, tier, vr, rk⟩ rfl rfl rfl
  cases rk <;> exact ⟨_, rfl⟩

/-- 定理 24（第157条第1款 vs 第157条第2款严格二元对偶及双重触发复合主定理）：
在同一底层走私普通货物案件（如偷逃税额 `20` 万元，第153条第一档 `0..36` 个月）上证明第157条两款的精确结构对偶与复合叠加律：
1. **单触第1款（武装掩护）**：罪数 `= 1`，`cumulativePunishment = false`，主罪名由 `.art153OrdinaryGoods` **跃迁**为 `.art151Para1WeaponsAmmoNuclearCounterfeit`（`84..180` 个月从重），无第277条副罪；
2. **单触第2款（暴力抗拒缉私）**：罪数 `= 2`，`cumulativePunishment = true`，主罪名**保持** `.art153OrdinaryGoods`（`0..36` 个月 + 倍比罚金），并叠加第277条副罪；
3. **双触第1款与第2款（既武装掩护又暴力抗拒缉私）**：走私本罪先依第1款升格为第151条第1款从重处罚，再依第2款与第277条实行双罪并罚（`crimeCount = 2`）；
4. 全域充要刻画：在已查明案件上，`cumulativePunishment = true ↔ violentOrThreateningResistance = .established`。 -/
theorem art157Para1_vs_art157Para2_sharpDuality_and_combinedDualTrigger_theorem :
    let base153Band : SmugglingSentenceBand :=
      ⟨.upToThreeYearsOrDetention, .taxMultipleFineOneToFive, false, false, some (20_000_000, 100_000_000)⟩
    let caseArmedOnly : Art157EnforcementEncounterFacts :=
      { baseSmugglingCommitted := .established
        baseCharge := .art153OrdinaryGoods
        baseBand := base153Band
        armedEscort := .established
        armedEscortArt151Tier := .basicPlot
        violentOrThreateningResistance := .negated }
    let caseResistOnly : Art157EnforcementEncounterFacts :=
      { baseSmugglingCommitted := .established
        baseCharge := .art153OrdinaryGoods
        baseBand := base153Band
        armedEscort := .negated
        violentOrThreateningResistance := .established
        resistanceKind := .art277Para1GeneralObstruction }
    let caseBoth : Art157EnforcementEncounterFacts :=
      { baseSmugglingCommitted := .established
        baseCharge := .art153OrdinaryGoods
        baseBand := base153Band
        armedEscort := .established
        armedEscortArt151Tier := .aggravatedTopPlot
        violentOrThreateningResistance := .established
        resistanceKind := .art277Para5PoliceAssaultBasic }
    (∃ oA oR oB,
      evaluateArt157ArmedEscortAndViolentResistance.expected caseArmedOnly = (.established, some oA) ∧
      evaluateArt157ArmedEscortAndViolentResistance.expected caseResistOnly = (.established, some oR) ∧
      evaluateArt157ArmedEscortAndViolentResistance.expected caseBoth = (.established, some oB) ∧
      oA.crimeCount = 1 ∧ oA.cumulativePunishment = false ∧
      oA.primarySmugglingCharge = .art151Para1WeaponsAmmoNuclearCounterfeit ∧
      oA.primarySmugglingBand.custodial = .sevenToFifteenYearsFixedTerm ∧
      oA.primarySmugglingBand.heavierWithinBand = true ∧
      oR.crimeCount = 2 ∧ oR.cumulativePunishment = true ∧
      oR.primarySmugglingCharge = .art153OrdinaryGoods ∧
      oR.primarySmugglingBand.custodial = .upToThreeYearsOrDetention ∧
      oR.secondaryArt277Outcome = some (.art277Para1GeneralObstruction, .upToThreeYearsSurveillanceOrFine) ∧
      oB.crimeCount = 2 ∧ oB.cumulativePunishment = true ∧
      oB.primarySmugglingCharge = .art151Para1WeaponsAmmoNuclearCounterfeit ∧
      oB.primarySmugglingBand.custodial = .lifeImprisonmentOnly ∧
      oB.primarySmugglingBand.heavierWithinBand = true ∧
      oB.secondaryArt277Outcome = some (.art277Para5PoliceAssaultBasic, .upToThreeYearsDetentionOrSurveillance)) ∧
    (∀ f : Art157EnforcementEncounterFacts,
      (∃ out, evaluateArt157ArmedEscortAndViolentResistance.expected f = (.established, some out) ∧
        out.cumulativePunishment = true) ↔
        f.baseSmugglingCommitted = .established ∧
        (f.armedEscort = .established ∨ f.armedEscort = .negated) ∧
        f.violentOrThreateningResistance = .established) := by
  refine ⟨⟨_, _, _, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl,
           rfl, rfl, rfl, rfl, rfl, rfl⟩, ?_⟩
  rintro ⟨bc, ch, bb, ae, tier, vr, rk⟩
  cases bc <;> cases ae <;> cases vr <;>
    simp [evaluateArt157ArmedEscortAndViolentResistance]

/-- 定理 25（走私罪全节三值证据未决状态无静默坍缩定理）：
核验从仿真枪鉴定（第5条）、淫秽物品目的（第152条第1款）、普通货物走私（第153条）、保税货物海关许可/补税状态（第154条）、
内海水域限制货物合法证明（第155条）、走私共犯通谋（第156条）到武装掩护/抗拒缉私（第157条）的全部关键构成要件在证据待查明（`.undetermined`）时，
均忠实输出 `(.undetermined, none)`，绝不静默坍缩为有罪或无罪。 -/
theorem smugglingThreeValuedFactStatus_undeterminedPreservation_noSilentCollapse :
    routeReplicaGunOrControlledKnife.expected
      { smugglingCommitted := .established, appraisedAsFirearm := .undetermined,
        forProfitOrIllegalCrimePurpose := .negated, hasOtherSeriousCircumstances := .negated,
        minorNeedNoPenalty := .negated } = (.undetermined, none) ∧
    evaluateArt152Para1ObsceneArticles.expected
      { actor := .naturalPerson, actCommitted := .established,
        forProfitOrDisseminationPurpose := .undetermined, videoTapesOrDiscs := 200 } =
      (.undetermined, none) ∧
    evaluateArt153NaturalPerson.expected
      { smugglingOrdinaryGoodsCommitted := .undetermined, evadedTaxFen := 50_000_000 } =
      (.undetermined, none) ∧
    evaluateArt153Unit.expected
      { unitSmugglingOrdinaryGoodsCommitted := .undetermined, evadedTaxFen := 100_000_000 } =
      (.undetermined, none) ∧
    evaluateArt154BondedOrTaxExemptSale.expected
      { actor := .naturalPerson, goodsKind := .bondedProcessingOrWarehouseGoods,
        withoutCustomsPermission := .established, unpaidPayableTax := .undetermined,
        unauthorizedDomesticSaleForProfit := .established, evadedTaxFen := 30_000_000 } =
      (.undetermined, none) ∧
    evaluateArt155IndirectSmuggling.expected
      { modality := .inlandTerritorialWaterBoundaryTransportTrade,
        cargoStatus := .restrictedOrOtherSmuggledCargo,
        targetCategoryCharge := .art153OrdinaryGoods,
        actCommitted := .established,
        isDirectFromSmugglerOrInCoveredWaters := .established,
        reachesStatutoryCrimeThresholdOrLargeAmount := true,
        lacksLegalCertificate := .undetermined } =
      (.undetermined, none) ∧
    evaluateArt156SmugglingAccomplice.expected
      { modality := .loansFundsAccountsInvoicesOrCertificates,
        principalSmugglingCharge := .art153OrdinaryGoods,
        principalCrimeEstablished := .established,
        conspiredWithSmuggler := .undetermined,
        assistanceProvided := .established } =
      (.undetermined, none) ∧
    evaluateArt157ArmedEscortAndViolentResistance.expected
      { baseSmugglingCommitted := .established,
        baseCharge := .art153OrdinaryGoods,
        baseBand := ⟨.upToThreeYearsOrDetention, .taxMultipleFineOneToFive, false, false, some (10_000_000, 50_000_000)⟩,
        armedEscort := .undetermined,
        violentOrThreateningResistance := .negated } =
      (.undetermined, none) ∧
    evaluateArt157ArmedEscortAndViolentResistance.expected
      { baseSmugglingCommitted := .established,
        baseCharge := .art153OrdinaryGoods,
        baseBand := ⟨.upToThreeYearsOrDetention, .taxMultipleFineOneToFive, false, false, some (10_000_000, 50_000_000)⟩,
        armedEscort := .negated,
        violentOrThreateningResistance := .undetermined } =
      (.undetermined, none) := by
  decide

/-! ## 五、全模块法源条号与款项锚点编译期精确回归锁 -/

example :
    let positions := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (r.source :: r.supporting.map (·.source)).map fun t =>
        (t.provision.article, t.provision.paragraph)
    [smugglingCustodialTiers.reading,
     smugglingPropertyPenalties.reading,
     smugglingActorKinds.reading,
     smugglingFixedTermMonthBounds.reading,
     smugglingMonthsWithinTier.reading,
     smugglingAllowsLife.reading,
     taxMultipleFineBoundsFen.reading,
     smugglingOffenceCharges.reading,
     bulletComponentAppraisals.reading,
     convertSmuggledGunParts.reading,
     routeBulletComponents.reading,
     routeReplicaGunOrControlledKnife.reading,
     contrabandThreeTierSeverities.reading,
     evaluateArt151Para1WeaponsAmmo.reading,
     evaluateArt151Para1CounterfeitCurrency.reading,
     borderDirections.reading,
     evaluateArt151Para2CulturalRelics.reading,
     evaluateArt151Para2RareWildlife.reading,
     contrabandTwoTierSeverities.reading,
     evaluateArt151Para3ProhibitedGoods.reading,
     evaluateArt152Para1ObsceneArticles.reading,
     evaluateArt152Para2Waste.reading,
     art153StatutoryAggravators.reading,
     art153TierOutcomes.reading,
     qualifiesArt17RepeatSmuggling.reading,
     evaluateArt153NaturalPerson.reading,
     evaluateArt153Unit.reading,
     batchPayableTaxFen.reading,
     accumulateUnhandledSmugglingTaxFen.reading,
     art154BondedOrTaxExemptKinds.reading,
     evaluateArt154BondedOrTaxExemptSale.reading,
     art155IndirectModalities.reading,
     art155CargoControlStatuses.reading,
     evaluateArt155IndirectSmuggling.reading,
     restrictedLicenseStatuses.reading,
     routeArt21RestrictedGoodsLicense.reading,
     smugglingConsummationTriggers.reading,
     evaluateArt22ConcealedAndArt23Consummation.reading,
     art156AssistanceModalities.reading,
     evaluateArt156SmugglingAccomplice.reading,
     art277AntiSmugglingObstructionKinds.reading,
     evaluateArt157ArmedEscortAndViolentResistance.reading].map positions =
    [[(151, "1"), (151, "2"), (151, "3"), (152, "1"), (153, "2"), (277, "1")],
     [(153, "1.3"), (151, "1"), (151, "3"), (153, "1.1"), (153, "2")],
     [(153, "2"), (153, "1")],
     [(99, "1"), (151, "1"), (151, "2"), (151, "3"), (153, "2")],
     [(99, "1"), (153, "2")],
     [(151, "1"), (153, "1.3"), (153, "2")],
     [(153, "1.1"), (99, "1"), (52, "1")],
     [(20, "1"), (1, "1"), (8, "1"), (5, "1"), (13, "1"), (4, "2")],
     [(4, "2"), (4, "1")],
     [(3, "1")],
     [(4, "1"), (4, "2")],
     [(5, "1"), (5, "2")],
     [(151, "1")],
     [(151, "1"), (151, "4"), (1, "1"), (1, "2"), (1, "3"), (24, "1")],
     [(6, "1"), (6, "2"), (6, "3"), (7, "1"), (151, "1")],
     [(151, "2"), (152, "2")],
     [(151, "2"), (8, "1"), (8, "2"), (8, "3"), (12, "2")],
     [(9, "1"), (9, "2"), (9, "3"), (9, "4"), (10, "1")],
     [(151, "3"), (152, "2")],
     [(151, "3"), (11, "1"), (11, "2")],
     [(152, "1"), (152, "3"), (13, "1"), (13, "2"), (13, "3")],
     [(152, "2"), (14, "1"), (14, "2"), (14, "3")],
     [(16, "2")],
     [(153, "1.1"), (153, "1.2"), (153, "1.3")],
     [(17, "1"), (153, "1.1")],
     [(153, "1"), (153, "1.1"), (153, "1.2"), (153, "1.3"), (16, "1"), (16, "2"), (17, "1")],
     [(153, "2"), (24, "2")],
     [(18, "1")],
     [(153, "3"), (18, "2"), (18, "1")],
     [(154, "1.1"), (154, "1.2")],
     [(154, "1"), (154, "1.1"), (154, "1.2"), (19, "1")],
     [(155, "1.1"), (155, "1.2")],
     [(155, "1.2"), (155, "1.1")],
     [(155, "1"), (155, "1.1"), (155, "1.2"), (347, "1"), (350, "1"), (20, "1"), (20, "2")],
     [(21, "1"), (21, "2"), (21, "3")],
     [(21, "1"), (21, "2"), (21, "3")],
     [(23, "1")],
     [(22, "1"), (23, "1"), (25, "1")],
     [(156, "1")],
     [(156, "1")],
     [(277, "1"), (277, "5")],
     [(157, "1"), (157, "2"), (151, "1"), (277, "1"), (277, "5")]] := rfl

end CnLaw.Semantics.Criminal.GeneralProvisions.SmugglingOffences
