import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国刑法》正当防卫与特殊防卫、侵犯公民人身权利核心罪名体系及配套司法解释模型

主法源：《中华人民共和国刑法》（2023-12-29 第十四届全国人大常委会第七次会议《中华人民共和国刑法修正案（十二）》修正、
2024-03-01 施行现行有效文本，`cn_08_001`，版别 `"2024-03-01"`）第20条、第99条、第232条、第233条、第234条、
第235条、第236条、第236条之一、第237条、第238条、第239条、第240条、第241条、第242条、第247条。

配套司法解释与答复（全部引文与公布原文及仓库语料逐字一致）：
1. 《最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释》
   （`法释〔2023〕3号`，2023-06-01 施行，待登记标识 `fashi_2023_3`，第1条至第16条）；
2. 《最高人民法院关于审理拐卖妇女儿童犯罪案件具体应用法律若干问题的解释》
   （`法释〔2016〕28号`，2017-01-01 施行，待登记标识 `fashi_2016_28`，第1条至第10条）；
3. 《最高人民法院研究室关于对在绑架勒索犯罪过程中对同一受害人又有抢劫行为应如何定罪问题的答复》
   （待登记标识 `fayan_2001_kidnap_robbery`，版别 `"2001-11-18"`）。

阅读与核验导航：
1. **共用主刑十五档整月边界、附加财产刑四类配置与第99条“以上、以下、以内”含本数规则**：
   统一刻画 `0..36`、`0..60`、`36..84`、`36..120`、`60..120`、`60..180`、`120..180`、`120..∞`（含无期或无期/死刑）、
   绝对无期或死刑（第239条第2款）、绝对死刑（第240条第1款情节特别严重）及罚金/没收财产规则。
2. **第20条正当防卫、防卫过当双要件合取门禁与第3款特殊防卫无过当优先覆写**：
   核验“正在进行的不法侵害+防卫意图+针对不法侵害人本人”三项前提、第2款防卫过当须**同时**具备“明显超过必要限度”
   与“造成重大损害”（仅具备其一仍属正当防卫、零刑事责任；二者兼备时必“应当减轻或者免除处罚”），以及第3款对正在进行的
   行凶、杀人、抢劫、强奸、绑架及其他严重危及人身安全的暴力犯罪采取防卫造成伤亡时绝对不属防卫过当、不负刑事责任。
3. **第232至235条及第247条生命健康犯罪谱系与刑讯逼供、暴力取证拟制转化**：
   对比故意杀人、过失致人死亡、故意伤害三阶、过失致人重伤（过失轻伤不入刑）与第247条司法工作人员刑讯逼供、暴力取证
   基础档（`0..36` 个月）及致人伤残、死亡时分别转依第234条、第232条**定罪从重处罚**。
4. **第236条、第236条之一、第237条及《法释〔2023〕3号》第1至16条未成年人性侵保护与照护职责竞合桥**：
   精确锚定 `< 10`、`< 14`、`14 ≤ age < 16`、`16 ≤ age < 18`、`≥ 18` 五段年龄边界，核验奸淫幼女不问同意一律从重、
   不满十周岁或幼女轻伤/严重性病直升十年以上/无期/死刑、艾滋病病毒感染认定重伤、《刑法修正案（十一）》第236条之一
   照护职责人员性侵罪及其第2款与《法释〔2023〕3号》第6条向强奸罪择一重竞合，以及网络隔空猥亵、直播竞合、成年被告人认罪从严、
   一般不适用缓刑、从业禁止与精神心理治疗康复赔偿。
5. **第238条非法拘禁暴力转化、索债拘禁分流与第239条绑架罪及绑架抢劫答复双轨罪数**：
   对比非法拘禁致重伤/死亡结果加重与“使用暴力致人伤残、死亡”向第234/232条转化、索取债务非法扣押拘禁排除绑架罪、
   绑架杀害或故意伤害被绑架人致重伤死亡绝对无期/死刑并处没收财产，以及绑架中抢劫同一被害人一罪从重同抢劫他人财物数罪并罚。
6. **第240至242条及《法释〔2016〕28号》第1至10条拐卖三档阶梯、欺骗利诱婴幼儿拟制与《刑法修正案（九）》收买一律入罪改革**：
   核验婴儿（`< 1`）、幼儿（`1 ≤ age < 6`）、儿童（`< 14`）边界、欺骗利诱婴幼儿脱离监护人视为“偷盗婴幼儿”直升十年以上、
   医疗福利人员出卖儿童与借介绍婚姻拐卖同串通骗婚诈骗分流、第241条第6款废除收买免责后仅允许从轻（儿童）或从轻减轻（妇女）
   以及收买后强奸、非法拘禁、伤害、组织卖淫、阻碍解救的数罪并罚与第242条聚众阻碍解救首要分子、暴力威胁参与者三向分流。

模型边界：每次核验针对单一行为人在具体案情事实下的三值逻辑构成要件（`.established` / `.negated` / `.undetermined`）、
罪名转化或竞合路由及分则法定刑幅度；法医损伤鉴定技术标准细节及自首、立功、数罪并罚具体合并刑期由外部鉴定与总则专题另核。
-/

namespace CnLaw.Semantics.Criminal.GeneralProvisions.PersonalRightsAndSelfDefense
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值逻辑合取确证充要引理"]
private theorem and_established_iff (a b : FactStatus) :
    a.and b = .established ↔ a = .established ∧ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值逻辑合取否定充要引理"]
private theorem and_negated_iff (a b : FactStatus) :
    a.and b = .negated ↔ a = .negated ∨ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值逻辑析取确证充要引理"]
private theorem or_established_iff (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值逻辑析取否定充要引理"]
private theorem or_negated_iff (a b : FactStatus) :
    a.or b = .negated ↔ a = .negated ∧ b = .negated := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值逻辑否定确证充要引理"]
private theorem not_established_iff (a : FactStatus) :
    a.not = .established ↔ a = .negated := by
  cases a <;> decide

@[legal_auxiliary "三值逻辑否定为假充要引理"]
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

/-! ## 一、共用主刑十五档整月边界、附加财产刑配置与第99条“以上、以下、以内”含本数规则 -/
/-- 第232条至第242条及第247条涉及的十五档法定主刑幅度。 -/
@[legal_model, legal_non_action] inductive PersonalRightsCustodialTier where
  | upToThreeYearsFixedTerm
  | upToThreeYearsOrDetention
  | upToThreeYearsDetentionOrSurveillance
  | upToThreeYearsOrPoliticalDeprivation
  | upToFiveYearsFixedTerm
  | upToFiveYearsOrDetention
  | threeToSevenYearsFixedTerm
  | threeToTenYearsFixedTerm
  | fiveToTenYearsFixedTerm
  | fiveToFifteenYearsFixedTerm
  | tenToFifteenYearsFixedTerm
  | tenYearsOrMoreOrLife
  | tenYearsOrMoreLifeOrDeath
  | lifeOrDeathOnly
  | deathPenaltyOnly
  deriving DecidableEq, Repr

@[legal_model] def personalRightsCustodialTiers :
    LegalModel (List PersonalRightsCustodialTier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 232 "1"
        "故意杀人的，处死刑、无期徒刑或者十年以上有期徒刑；情节较轻的，处三年以上十年以下有期徒刑。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 233 "1"
         "过失致人死亡的，处三年以上七年以下有期徒刑；情节较轻的，处三年以下有期徒刑。本法另有规定的，依照规定。",
        .relatedProvision, "第233条分设三年以上七年以下有期徒刑与三年以下有期徒刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 234 "1"
         "故意伤害他人身体的，处三年以下有期徒刑、拘役或者管制。",
        .relatedProvision, "第234条第1款处三年以下有期徒刑、拘役或者管制。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 234 "2"
         "犯前款罪，致人重伤的，处三年以上十年以下有期徒刑；致人死亡或者以特别残忍手段致人重伤造成严重残疾的，处十年以上有期徒刑、无期徒刑或者死刑。本法另有规定的，依照规定。",
        .relatedProvision, "第234条第2款分设三至十年与十年以上、无期或者死刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 235 "1"
         "过失伤害他人致人重伤的，处三年以下有期徒刑或者拘役。本法另有规定的，依照规定。",
        .relatedProvision, "第235条处三年以下有期徒刑或者拘役。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 237 "1"
         "以暴力、胁迫或者其他方法强制猥亵他人或者侮辱妇女的，处五年以下有期徒刑或者拘役。",
        .relatedProvision, "第237条第1款处五年以下有期徒刑或者拘役。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 237 "2"
         "聚众或者在公共场所当众犯前款罪的，或者有其他恶劣情节的，处五年以上有期徒刑。",
        .relatedProvision, "第237条第2款处五年以上有期徒刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 237 "3"
         "猥亵儿童的，处五年以下有期徒刑；有下列情形之一的，处五年以上有期徒刑：",
        .relatedProvision, "第237条第3款分设五年以下有期徒刑与五年以上有期徒刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 238 "1"
         "非法拘禁他人或者以其他方法非法剥夺他人人身自由的，处三年以下有期徒刑、拘役、管制或者剥夺政治权利。具有殴打、侮辱情节的，从重处罚。",
        .relatedProvision, "第238条第1款处三年以下有期徒刑、拘役、管制或者剥夺政治权利。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 238 "2"
         "犯前款罪，致人重伤的，处三年以上十年以下有期徒刑；致人死亡的，处十年以上有期徒刑。使用暴力致人伤残、死亡的，依照本法第二百三十四条、第二百三十二条的规定定罪处罚。",
        .relatedProvision, "第238条第2款致人死亡处十年以上有期徒刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 239 "1"
         "以勒索财物为目的绑架他人的，或者绑架他人作为人质的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产；情节较轻的，处五年以上十年以下有期徒刑，并处罚金。",
        .relatedProvision, "第239条第1款分设十年以上或无期与五年以上十年以下有期徒刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 239 "2"
         "犯前款罪，杀害被绑架人的，或者故意伤害被绑架人，致人重伤、死亡的，处无期徒刑或者死刑，并处没收财产。",
        .relatedProvision, "第239条第2款处无期徒刑或者死刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "1"
         "拐卖妇女、儿童的，处五年以上十年以下有期徒刑，并处罚金；有下列情形之一的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产；情节特别严重的，处死刑，并处没收财产：",
        .relatedProvision, "第240条第1款情节特别严重的处死刑。"⟩]
     methods := [.literal, .systematic]
     conclusion := "侵犯公民人身权利核心罪名体系横跨三年以下至绝对无期/死刑及绝对死刑共十五档主刑配置。"
     scopeNote := "按 1 年 = 12 个整月换算；单罪有期徒刑未标明上限之“五年以上有期徒刑”“十年以上有期徒刑”依总则第45条封顶于十五年（180个月）。" },
   [.upToThreeYearsFixedTerm,
    .upToThreeYearsOrDetention,
    .upToThreeYearsDetentionOrSurveillance,
    .upToThreeYearsOrPoliticalDeprivation,
    .upToFiveYearsFixedTerm,
    .upToFiveYearsOrDetention,
    .threeToSevenYearsFixedTerm,
    .threeToTenYearsFixedTerm,
    .fiveToTenYearsFixedTerm,
    .fiveToFifteenYearsFixedTerm,
    .tenToFifteenYearsFixedTerm,
    .tenYearsOrMoreOrLife,
    .tenYearsOrMoreLifeOrDeath,
    .lifeOrDeathOnly,
    .deathPenaltyOnly]⟩

@[legal_model] def personalRightsCustodialTierTerms :
    LegalModel.EnumerationMapping personalRightsCustodialTiers :=
  { entries := [
      ("处三年以下有期徒刑。", [.upToThreeYearsFixedTerm]),
      ("三年以下有期徒刑或者拘役", [.upToThreeYearsOrDetention]),
      ("拘役或者管制", [.upToThreeYearsDetentionOrSurveillance]),
      ("或者剥夺政治权利", [.upToThreeYearsOrPoliticalDeprivation]),
      ("处五年以下有期徒刑；", [.upToFiveYearsFixedTerm]),
      ("五年以下有期徒刑或者拘役", [.upToFiveYearsOrDetention]),
      ("三年以上七年以下有期徒刑", [.threeToSevenYearsFixedTerm]),
      ("三年以上十年以下有期徒刑", [.threeToTenYearsFixedTerm]),
      ("五年以上十年以下有期徒刑", [.fiveToTenYearsFixedTerm]),
      ("处五年以上有期徒刑", [.fiveToFifteenYearsFixedTerm]),
      ("处十年以上有期徒刑。", [.tenToFifteenYearsFixedTerm]),
      ("十年以上有期徒刑或者无期徒刑", [.tenYearsOrMoreOrLife]),
      ("无期徒刑或者死刑。", [.tenYearsOrMoreLifeOrDeath]),
      ("处无期徒刑或者死刑", [.lifeOrDeathOnly]),
      ("处死刑，并处没收财产", [.deathPenaltyOnly])] }
/-- 人身权利罪名体系的四类附加财产刑配置（无附加财产刑、必并处罚金、必并处罚金或者没收财产、必并处没收财产）。 -/
@[legal_model, legal_non_action] inductive PersonalRightsPropertyPenalty where
  | noPropertyPenalty
  | mandatoryFine
  | mandatoryFineOrConfiscation
  | mandatoryConfiscation
  deriving DecidableEq, Repr

@[legal_model] def personalRightsPropertyPenalties :
    LegalModel (List PersonalRightsPropertyPenalty) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 239 "1"
        "以勒索财物为目的绑架他人的，或者绑架他人作为人质的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产；情节较轻的，处五年以上十年以下有期徒刑，并处罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 234 "1"
         "故意伤害他人身体的，处三年以下有期徒刑、拘役或者管制。",
        .relatedProvision, "第232至238条、第241条、第242条及第247条本条不设附加财产刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 239 "2"
         "犯前款罪，杀害被绑架人的，或者故意伤害被绑架人，致人重伤、死亡的，处无期徒刑或者死刑，并处没收财产。",
        .relatedProvision, "第239条第2款重度绑架结果必并处没收财产。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "1"
         "拐卖妇女、儿童的，处五年以上十年以下有期徒刑，并处罚金；有下列情形之一的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产；情节特别严重的，处死刑，并处没收财产：",
        .relatedProvision, "第240条第1款三档依次配置并处罚金、并处罚金或者没收财产、并处没收财产。"⟩]
     methods := [.literal, .systematic]
     conclusion := "本模块分则条文仅在绑架罪与拐卖妇女、儿童罪配置必并处罚金或没收财产，其余人身犯罪条文本条不设罚金或没收财产。"
     scopeNote := "判处死刑或无期徒刑时的政治权利剥夺等附加刑另依刑法总则第57条核定。" },
   [.noPropertyPenalty,
    .mandatoryFine,
    .mandatoryFineOrConfiscation,
    .mandatoryConfiscation]⟩

@[legal_model] def personalRightsPropertyPenaltyTerms :
    LegalModel.EnumerationMapping personalRightsPropertyPenalties :=
  { entries := [
      ("拘役或者管制。", [.noPropertyPenalty]),
      ("并处罚金。", [.mandatoryFine]),
      ("并处罚金或者没收财产", [.mandatoryFineOrConfiscation]),
      ("并处没收财产。", [.mandatoryConfiscation])] }
/-- 各档主刑对应的有期徒刑整月数上下限 `Option (下限整月 × Option 上限整月)`；`none` 表示该档绝对排除有期徒刑（仅限无期/死刑或仅限死刑），内层 `none` 表示定期刑自120个月起可延伸至无期徒刑或死刑。 -/
@[legal_model] def personalRightsFixedTermBounds :
    LegalModel (PersonalRightsCustodialTier → Option (Nat × Option Nat)) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
        "本法所称以上、以下、以内，包括本数。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 232 "1"
         "故意杀人的，处死刑、无期徒刑或者十年以上有期徒刑；情节较轻的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "第232条十年以上有期徒刑、无期徒刑或死刑及三至十年有期徒刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 233 "1"
         "过失致人死亡的，处三年以上七年以下有期徒刑；情节较轻的，处三年以下有期徒刑。本法另有规定的，依照规定。",
        .relatedProvision, "第233条三至七年及三年以下有期徒刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 237 "3"
         "猥亵儿童的，处五年以下有期徒刑；有下列情形之一的，处五年以上有期徒刑：",
        .relatedProvision, "第237条第3款五年以下及五年以上（封顶十五年即180个月）有期徒刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 238 "2"
         "犯前款罪，致人重伤的，处三年以上十年以下有期徒刑；致人死亡的，处十年以上有期徒刑。使用暴力致人伤残、死亡的，依照本法第二百三十四条、第二百三十二条的规定定罪处罚。",
        .relatedProvision, "第238条第2款致人死亡处十年以上（封顶十五年即180个月）有期徒刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 239 "2"
         "犯前款罪，杀害被绑架人的，或者故意伤害被绑架人，致人重伤、死亡的，处无期徒刑或者死刑，并处没收财产。",
        .relatedProvision, "第239条第2款仅限无期徒刑或者死刑，不含任何有期徒刑区间。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "1"
         "拐卖妇女、儿童的，处五年以上十年以下有期徒刑，并处罚金；有下列情形之一的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产；情节特别严重的，处死刑，并处没收财产：",
        .relatedProvision, "第240条第1款情节特别严重仅限死刑，不含任何有期徒刑区间。"⟩]
     methods := [.literal, .systematic]
     conclusion := "除第239条第2款（无期或死刑）与第240条第1款最高档（死刑）绝对排除有期徒刑外，其余十三档均对应明确整月起止边界，且依第99条均包含本数。"
     scopeNote := "1 年 = 12 个月；未单列起刑年数的基础档以 0 个月为分则区间下限表征。" },
   fun
   | .upToThreeYearsFixedTerm => some (0, some 36)
   | .upToThreeYearsOrDetention => some (0, some 36)
   | .upToThreeYearsDetentionOrSurveillance => some (0, some 36)
   | .upToThreeYearsOrPoliticalDeprivation => some (0, some 36)
   | .upToFiveYearsFixedTerm => some (0, some 60)
   | .upToFiveYearsOrDetention => some (0, some 60)
   | .threeToSevenYearsFixedTerm => some (36, some 84)
   | .threeToTenYearsFixedTerm => some (36, some 120)
   | .fiveToTenYearsFixedTerm => some (60, some 120)
   | .fiveToFifteenYearsFixedTerm => some (60, some 180)
   | .tenToFifteenYearsFixedTerm => some (120, some 180)
   | .tenYearsOrMoreOrLife => some (120, none)
   | .tenYearsOrMoreLifeOrDeath => some (120, none)
   | .lifeOrDeathOnly => none
   | .deathPenaltyOnly => none⟩
/-- 依《刑法》第99条“以上、以下、以内，包括本数”判定定期自由刑整月数是否落入指定主刑档位。 -/
@[legal_model] def personalRightsMonthsWithinTier :
    LegalModel (PersonalRightsCustodialTier → Nat → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
        "本法所称以上、以下、以内，包括本数。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 239 "2"
         "犯前款罪，杀害被绑架人的，或者故意伤害被绑架人，致人重伤、死亡的，处无期徒刑或者死刑，并处没收财产。",
        .relatedProvision, "仅限无期徒刑或者死刑之档位对任何有期整月数均返回 false。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "1"
         "拐卖妇女、儿童的，处五年以上十年以下有期徒刑，并处罚金；有下列情形之一的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产；情节特别严重的，处死刑，并处没收财产：",
        .relatedProvision, "仅限死刑之档位对任何有期整月数均返回 false。"⟩]
     methods := [.literal, .systematic]
     conclusion := "仅当主刑档位允许有期徒刑且整月数落入含本数上下限区间时返回 true。"
     scopeNote := "无期徒刑与死刑适用资格由 `personalRightsLifeDeathEligibility` 独立核定。" },
   fun tier months =>
     match personalRightsFixedTermBounds.expected tier with
     | none => false
     | some (lo, some hi) => decide (lo ≤ months ∧ months ≤ hi)
     | some (lo, none) => decide (lo ≤ months)⟩
/-- 各档主刑是否允许判处无期徒刑及是否允许判处死刑 `(允许无期徒刑, 允许死刑)`。 -/
@[legal_model] def personalRightsLifeDeathEligibility :
    LegalModel (PersonalRightsCustodialTier → Bool × Bool) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 239 "2"
        "犯前款罪，杀害被绑架人的，或者故意伤害被绑架人，致人重伤、死亡的，处无期徒刑或者死刑，并处没收财产。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 232 "1"
         "故意杀人的，处死刑、无期徒刑或者十年以上有期徒刑；情节较轻的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "第232条基本档允许无期徒刑与死刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 238 "2"
         "犯前款罪，致人重伤的，处三年以上十年以下有期徒刑；致人死亡的，处十年以上有期徒刑。使用暴力致人伤残、死亡的，依照本法第二百三十四条、第二百三十二条的规定定罪处罚。",
        .relatedProvision, "第238条第2款致人死亡未转化时最高为有期徒刑，不含无期或死刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 239 "1"
         "以勒索财物为目的绑架他人的，或者绑架他人作为人质的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产；情节较轻的，处五年以上十年以下有期徒刑，并处罚金。",
        .relatedProvision, "第239条第1款基本档允许无期徒刑但不含死刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "1"
         "拐卖妇女、儿童的，处五年以上十年以下有期徒刑，并处罚金；有下列情形之一的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产；情节特别严重的，处死刑，并处没收财产：",
        .relatedProvision, "第240条第1款加重档允许无期徒刑，情节特别严重档仅处死刑。"⟩]
     methods := [.literal, .systematic]
     conclusion := "十五档主刑中仅四档允许无期徒刑或死刑，其中 `tenYearsOrMoreOrLife` 仅允许无期徒刑而不含死刑，`deathPenaltyOnly` 仅处死刑。"
     scopeNote := "死刑裁量与死缓适用另依刑法总则第48条、第49条核定。" },
   fun
   | .tenYearsOrMoreOrLife => (true, false)
   | .tenYearsOrMoreLifeOrDeath => (true, true)
   | .lifeOrDeathOnly => (true, true)
   | .deathPenaltyOnly => (false, true)
   | _ => (false, false)⟩
/-- 法定刑幅度完整表征：主刑档位、附加财产刑、是否具有法定“从重处罚”情节、以及是否适用“较重的从重处罚幅度”。 -/
@[legal_model] structure PersonalRightsSentenceBand where
  custodial : PersonalRightsCustodialTier
  property : PersonalRightsPropertyPenalty
  mandatoryHeavierWithinTier : Bool
  enhancedHeavierAmplitude : Bool
  deriving DecidableEq, Repr

/-- 定理 1：十五档主刑整月上下限、第99条“以上、以下”含本数 `±1` 月边界及无期/死刑准入全表核验。 -/
theorem personalRightsCustodialBounds_and_art99_inclusive_edges :
    personalRightsFixedTermBounds.expected .upToThreeYearsFixedTerm = some (0, some 36) ∧
    personalRightsFixedTermBounds.expected .upToFiveYearsFixedTerm = some (0, some 60) ∧
    personalRightsFixedTermBounds.expected .threeToSevenYearsFixedTerm = some (36, some 84) ∧
    personalRightsFixedTermBounds.expected .threeToTenYearsFixedTerm = some (36, some 120) ∧
    personalRightsFixedTermBounds.expected .fiveToTenYearsFixedTerm = some (60, some 120) ∧
    personalRightsFixedTermBounds.expected .fiveToFifteenYearsFixedTerm = some (60, some 180) ∧
    personalRightsFixedTermBounds.expected .tenToFifteenYearsFixedTerm = some (120, some 180) ∧
    personalRightsFixedTermBounds.expected .tenYearsOrMoreOrLife = some (120, none) ∧
    personalRightsFixedTermBounds.expected .tenYearsOrMoreLifeOrDeath = some (120, none) ∧
    personalRightsFixedTermBounds.expected .lifeOrDeathOnly = none ∧
    personalRightsFixedTermBounds.expected .deathPenaltyOnly = none ∧
    personalRightsMonthsWithinTier.expected .upToThreeYearsFixedTerm 0 = true ∧
    personalRightsMonthsWithinTier.expected .upToThreeYearsFixedTerm 36 = true ∧
    personalRightsMonthsWithinTier.expected .upToThreeYearsFixedTerm 37 = false ∧
    personalRightsMonthsWithinTier.expected .upToThreeYearsOrDetention 36 = true ∧
    personalRightsMonthsWithinTier.expected .upToThreeYearsOrDetention 37 = false ∧
    personalRightsMonthsWithinTier.expected .upToThreeYearsDetentionOrSurveillance 36 = true ∧
    personalRightsMonthsWithinTier.expected .upToThreeYearsDetentionOrSurveillance 37 = false ∧
    personalRightsMonthsWithinTier.expected .upToThreeYearsOrPoliticalDeprivation 36 = true ∧
    personalRightsMonthsWithinTier.expected .upToThreeYearsOrPoliticalDeprivation 37 = false ∧
    personalRightsMonthsWithinTier.expected .upToFiveYearsFixedTerm 60 = true ∧
    personalRightsMonthsWithinTier.expected .upToFiveYearsFixedTerm 61 = false ∧
    personalRightsMonthsWithinTier.expected .upToFiveYearsOrDetention 60 = true ∧
    personalRightsMonthsWithinTier.expected .upToFiveYearsOrDetention 61 = false ∧
    personalRightsMonthsWithinTier.expected .threeToSevenYearsFixedTerm 35 = false ∧
    personalRightsMonthsWithinTier.expected .threeToSevenYearsFixedTerm 36 = true ∧
    personalRightsMonthsWithinTier.expected .threeToSevenYearsFixedTerm 84 = true ∧
    personalRightsMonthsWithinTier.expected .threeToSevenYearsFixedTerm 85 = false ∧
    personalRightsMonthsWithinTier.expected .threeToTenYearsFixedTerm 35 = false ∧
    personalRightsMonthsWithinTier.expected .threeToTenYearsFixedTerm 36 = true ∧
    personalRightsMonthsWithinTier.expected .threeToTenYearsFixedTerm 120 = true ∧
    personalRightsMonthsWithinTier.expected .threeToTenYearsFixedTerm 121 = false ∧
    personalRightsMonthsWithinTier.expected .fiveToTenYearsFixedTerm 59 = false ∧
    personalRightsMonthsWithinTier.expected .fiveToTenYearsFixedTerm 60 = true ∧
    personalRightsMonthsWithinTier.expected .fiveToTenYearsFixedTerm 120 = true ∧
    personalRightsMonthsWithinTier.expected .fiveToTenYearsFixedTerm 121 = false ∧
    personalRightsMonthsWithinTier.expected .fiveToFifteenYearsFixedTerm 59 = false ∧
    personalRightsMonthsWithinTier.expected .fiveToFifteenYearsFixedTerm 60 = true ∧
    personalRightsMonthsWithinTier.expected .fiveToFifteenYearsFixedTerm 180 = true ∧
    personalRightsMonthsWithinTier.expected .fiveToFifteenYearsFixedTerm 181 = false ∧
    personalRightsMonthsWithinTier.expected .tenToFifteenYearsFixedTerm 119 = false ∧
    personalRightsMonthsWithinTier.expected .tenToFifteenYearsFixedTerm 120 = true ∧
    personalRightsMonthsWithinTier.expected .tenToFifteenYearsFixedTerm 180 = true ∧
    personalRightsMonthsWithinTier.expected .tenToFifteenYearsFixedTerm 181 = false ∧
    personalRightsMonthsWithinTier.expected .tenYearsOrMoreOrLife 119 = false ∧
    personalRightsMonthsWithinTier.expected .tenYearsOrMoreOrLife 120 = true ∧
    personalRightsMonthsWithinTier.expected .tenYearsOrMoreLifeOrDeath 119 = false ∧
    personalRightsMonthsWithinTier.expected .tenYearsOrMoreLifeOrDeath 120 = true ∧
    personalRightsMonthsWithinTier.expected .lifeOrDeathOnly 180 = false ∧
    personalRightsMonthsWithinTier.expected .deathPenaltyOnly 180 = false ∧
    personalRightsLifeDeathEligibility.expected .tenToFifteenYearsFixedTerm = (false, false) ∧
    personalRightsLifeDeathEligibility.expected .tenYearsOrMoreOrLife = (true, false) ∧
    personalRightsLifeDeathEligibility.expected .tenYearsOrMoreLifeOrDeath = (true, true) ∧
    personalRightsLifeDeathEligibility.expected .lifeOrDeathOnly = (true, true) ∧
    personalRightsLifeDeathEligibility.expected .deathPenaltyOnly = (false, true) := by
  repeat (first | constructor | rfl)

/-- 定理 2：任意主刑档位下定期刑整月数合度判定的充要条件（含第239条第2款、第240条最高档对有期徒刑的排除）。 -/
theorem personalRightsMonthsWithinTier_iff (tier : PersonalRightsCustodialTier) (months : Nat) :
    personalRightsMonthsWithinTier.expected tier months = true ↔
      match personalRightsFixedTermBounds.expected tier with
      | none => False
      | some (lo, some hi) => lo ≤ months ∧ months ≤ hi
      | some (lo, none) => lo ≤ months := by
  cases tier <;>
    dsimp only [personalRightsMonthsWithinTier, personalRightsFixedTermBounds] <;>
    simp

/-! ## 二、第20条正当防卫、防卫过当双要件合取门禁与第3款特殊防卫无过当优先覆写 -/
/-- 《刑法》第20条第1款正当防卫所保护的四类合法权益主体域。 -/
@[legal_model, legal_non_action] inductive ProtectedRightDomain where
  | stateInterest
  | publicInterest
  | selfRights
  | otherPersonRights
  deriving DecidableEq, Repr

@[legal_model] def protectedRightDomains :
    LegalModel (List ProtectedRightDomain) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 20 "1"
        "为了使国家、公共利益、本人或者他人的人身、财产和其他权利免受正在进行的不法侵害，而采取的制止不法侵害的行为，对不法侵害人造成损害的，属于正当防卫，不负刑事责任。"
     methods := [.literal]
     conclusion := "正当防卫不仅涵盖本人人身财产权利，亦涵盖国家利益、公共利益以及他人的人身、财产和其他权利（含见义勇为防卫）。"
     scopeNote := "受保护权益须面临正在进行的不法侵害。" },
   [.stateInterest,
    .publicInterest,
    .selfRights,
    .otherPersonRights]⟩

@[legal_model] def protectedRightDomainTerms :
    LegalModel.EnumerationMapping protectedRightDomains :=
  { entries := [
      ("国家", [.stateInterest]),
      ("公共利益", [.publicInterest]),
      ("本人", [.selfRights]),
      ("他人的人身、财产和其他权利", [.otherPersonRights])] }
/-- 《刑法》第20条第3款特殊防卫（无过当防卫）列举的六类严重危及人身安全的正在进行暴力犯罪。 -/
@[legal_model, legal_non_action] inductive SpecialDefenseViolentCrime where
  | violentAssault
  | homicide
  | robbery
  | rape
  | kidnapping
  | otherLifeEndangeringViolentCrime
  deriving DecidableEq, Repr

@[legal_model] def specialDefenseViolentCrimes :
    LegalModel (List SpecialDefenseViolentCrime) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 20 "3"
        "对正在进行行凶、杀人、抢劫、强奸、绑架以及其他严重危及人身安全的暴力犯罪，采取防卫行为，造成不法侵害人伤亡的，不属于防卫过当，不负刑事责任。"
     methods := [.literal]
     conclusion := "对正在进行行凶、杀人、抢劫、强奸、绑架以及其他严重危及人身安全的暴力犯罪采取防卫造成伤亡的，适用第20条第3款特殊防卫。"
     scopeNote := "“其他严重危及人身安全的暴力犯罪”须达到与行凶、杀人、抢劫、强奸、绑架相当的严重危及人身安全暴力程度。" },
   [.violentAssault,
    .homicide,
    .robbery,
    .rape,
    .kidnapping,
    .otherLifeEndangeringViolentCrime]⟩

@[legal_model] def specialDefenseViolentCrimeTerms :
    LegalModel.EnumerationMapping specialDefenseViolentCrimes :=
  { entries := [
      ("行凶", [.violentAssault]),
      ("杀人", [.homicide]),
      ("抢劫", [.robbery]),
      ("强奸", [.rape]),
      ("绑架", [.kidnapping]),
      ("其他严重危及人身安全的暴力", [.otherLifeEndangeringViolentCrime])] }
/-- 《刑法》第20条第1至3款防卫行为的四类定性与刑责结论。 -/
@[legal_model, legal_non_action] inductive SelfDefenseOutcome where
  | notJustifiableDefense
  | ordinaryJustifiableDefenseExempt
  | specialDefenseExempt
  | excessiveDefenseMandatoryMitigationOrExemption
  deriving DecidableEq, Repr

@[legal_model] def selfDefenseOutcomes :
    LegalModel (List SelfDefenseOutcome) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 20 "1"
        "为了使国家、公共利益、本人或者他人的人身、财产和其他权利免受正在进行的不法侵害，而采取的制止不法侵害的行为，对不法侵害人造成损害的，属于正当防卫，不负刑事责任。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 20 "2"
         "正当防卫明显超过必要限度造成重大损害的，应当负刑事责任，但是应当减轻或者免除处罚。",
        .relatedProvision, "明显超过必要限度造成重大损害的构成防卫过当，应当减轻或者免除处罚。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 20 "3"
         "对正在进行行凶、杀人、抢劫、强奸、绑架以及其他严重危及人身安全的暴力犯罪，采取防卫行为，造成不法侵害人伤亡的，不属于防卫过当，不负刑事责任。",
        .relatedProvision, "针对严重危及人身安全的暴力犯罪造成不法侵害人伤亡的，不属于防卫过当，不负刑事责任。"⟩]
     methods := [.literal, .systematic]
     conclusion := "防卫评价严格区分不具备防卫前提、普通正当防卫免责、特殊防卫无过当免责、以及防卫过当必减免处罚四类法律后果。"
     scopeNote := "防卫不适时（事前加害或事后报复）或故意侵害无辜第三人不满足第20条第1款前提。" },
   [.notJustifiableDefense,
    .ordinaryJustifiableDefenseExempt,
    .specialDefenseExempt,
    .excessiveDefenseMandatoryMitigationOrExemption]⟩

@[legal_model] def selfDefenseOutcomeTerms :
    LegalModel.EnumerationMapping selfDefenseOutcomes :=
  { entries := [
      ("正在进行的不法侵害", [.notJustifiableDefense]),
      ("属于正当防卫，不负刑事责任", [.ordinaryJustifiableDefenseExempt]),
      ("不属于防卫过当，不负刑事责任", [.specialDefenseExempt]),
      ("应当减轻或者免除处罚", [.excessiveDefenseMandatoryMitigationOrExemption])] }
/-- 《刑法》第20条防卫案件三值事实输入。 -/
@[legal_model] structure Art20DefenseFacts where
  protectedDomain : Option ProtectedRightDomain
  unlawfulInfringementOngoing : FactStatus
  defensiveIntent : FactStatus
  directedAtAssailant : FactStatus
  isSpecialViolentCrime : FactStatus
  specialViolentCrimeKind : Option SpecialDefenseViolentCrime
  exceedsNecessaryLimitClearly : FactStatus
  causesMajorHarm : FactStatus
  causedAssailantInjuryOrDeath : FactStatus
  deriving DecidableEq, Repr

/-- 《刑法》第20条防卫评价结构化输出：定性结论、是否不负刑事责任、是否触发法定“应当减轻或者免除处罚”。 -/
@[legal_model] structure Art20DefenseEvaluation where
  outcome : SelfDefenseOutcome
  noCriminalLiability : FactStatus
  mandatoryMitigationOrExemption : Bool
  deriving DecidableEq, Repr
/-- 《刑法》第20条第1款正当防卫前提三要件判定：须保护合法权益域明确，且同时具备“正在进行的不法侵害”、防卫意图及针对“不法侵害人”本人。 -/
@[legal_model] def qualifiesArt20DefensePrerequisite :
    LegalModel (Art20DefenseFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 20 "1"
        "为了使国家、公共利益、本人或者他人的人身、财产和其他权利免受正在进行的不法侵害，而采取的制止不法侵害的行为，对不法侵害人造成损害的，属于正当防卫，不负刑事责任。"
     methods := [.literal]
     conclusion := "仅当受保护权益存在，且不法侵害正在进行、行为出于制止不法侵害的防卫意图并针对不法侵害人本人实施时，防卫前提确证成立；任一核心要件被否定时前提否定。"
     scopeNote := "事后防卫（不法侵害已结束）或针对第三人泄愤将导致前提直接为 `.negated`。"
     externalFacts := ["不法侵害起止时间、防卫人主观防卫认识与防卫对象同一性。"] },
   fun f =>
     match f.protectedDomain with
     | none => .negated
     | some _ =>
       f.unlawfulInfringementOngoing.and (f.defensiveIntent.and f.directedAtAssailant)⟩
/-- 《刑法》第20条第2款结合第3款的“防卫过当”合取判定：须防卫前提成立、不属于第3款特殊防卫情形，且**同时**满足“明显超过必要限度”与“造成重大损害”。 -/
@[legal_model] def qualifiesArt20ExcessiveDefense :
    LegalModel (Art20DefenseFacts → FactStatus) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 20 "2"
        "正当防卫明显超过必要限度造成重大损害的，应当负刑事责任，但是应当减轻或者免除处罚。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 20 "1"
         "为了使国家、公共利益、本人或者他人的人身、财产和其他权利免受正在进行的不法侵害，而采取的制止不法侵害的行为，对不法侵害人造成损害的，属于正当防卫，不负刑事责任。",
        .relatedProvision, "防卫过当以符合第1款防卫起因、时间、对象与意图前提为基础。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 20 "3"
         "对正在进行行凶、杀人、抢劫、强奸、绑架以及其他严重危及人身安全的暴力犯罪，采取防卫行为，造成不法侵害人伤亡的，不属于防卫过当，不负刑事责任。",
        .relatedProvision, "符合第3款特殊防卫情形时依法排除防卫过当。"⟩]
     methods := [.literal, .systematic]
     conclusion := "防卫过当以“明显超过必要限度”与“造成重大损害”二者合取为充要过当条件，并受第20条第3款特殊防卫阻断。"
     scopeNote := "若仅手段明显超过限度但未造成重大损害，或虽造成重大损害但未明显超过必要限度，合取结果均为 `.negated`（不构成防卫过当）。"
     externalFacts := ["防卫强度与侵害强度对比、损害后果严重程度及侵害是否属严重危及人身安全暴力犯罪。"] },
   fun f =>
     (qualifiesArt20DefensePrerequisite.expected f).and
       (f.isSpecialViolentCrime.not.and
         (f.exceedsNecessaryLimitClearly.and f.causesMajorHarm))⟩
/-- 《刑法》第20条第1至3款完整防卫裁断模型：第3款特殊防卫优先无条件免责；非特殊防卫下双要件合取不成立即依第1款免责，双要件均确证成立则依第2款负刑事责任但必应当减轻或者免除处罚。 -/
@[legal_model] def evaluateArt20SelfDefense :
    LegalModel (Art20DefenseFacts → Option Art20DefenseEvaluation) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 20 "3"
        "对正在进行行凶、杀人、抢劫、强奸、绑架以及其他严重危及人身安全的暴力犯罪，采取防卫行为，造成不法侵害人伤亡的，不属于防卫过当，不负刑事责任。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 20 "1"
         "为了使国家、公共利益、本人或者他人的人身、财产和其他权利免受正在进行的不法侵害，而采取的制止不法侵害的行为，对不法侵害人造成损害的，属于正当防卫，不负刑事责任。",
        .relatedProvision, "普通正当防卫不负刑事责任。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 20 "2"
         "正当防卫明显超过必要限度造成重大损害的，应当负刑事责任，但是应当减轻或者免除处罚。",
        .relatedProvision, "防卫过当应当负刑事责任，但是应当减轻或者免除处罚。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第20条第3款对严重危及人身安全的暴力犯罪防卫致伤亡直接确证 `noCriminalLiability = .established`；一般防卫中仅双过当要件同时确证方进入第2款必减免处罚。"
     scopeNote := "当防卫前提未决、或是否属特殊防卫未决且过当与否未排除时返回 `none`（证据未决挂起）。"
     externalFacts := ["正在进行的不法侵害性质、防卫限度与损害后果鉴定意见。"] },
   fun f =>
     match qualifiesArt20DefensePrerequisite.expected f with
     | .negated => some ⟨.notJustifiableDefense, .negated, false⟩
     | .undetermined => none
     | .established =>
       match f.isSpecialViolentCrime with
       | .established =>
         match f.specialViolentCrimeKind with
         | some _ => some ⟨.specialDefenseExempt, .established, false⟩
         | none => none
       | .negated =>
         match f.exceedsNecessaryLimitClearly.and f.causesMajorHarm with
         | .negated => some ⟨.ordinaryJustifiableDefenseExempt, .established, false⟩
         | .established => some ⟨.excessiveDefenseMandatoryMitigationOrExemption, .negated, true⟩
         | .undetermined => none
       | .undetermined => none⟩
/-- 定理 3：第20条第1款防卫前提的三值充要特征，以及事后防卫、无防卫意图或针对第三人时直接排除正当防卫。 -/
theorem art20DefensePrerequisite_iff_and_timing_target_bar (f : Art20DefenseFacts) :
    (qualifiesArt20DefensePrerequisite.expected f = .established ↔
      f.protectedDomain.isSome = true ∧
      f.unlawfulInfringementOngoing = .established ∧
      f.defensiveIntent = .established ∧
      f.directedAtAssailant = .established) ∧
    (qualifiesArt20DefensePrerequisite.expected f = .negated →
      evaluateArt20SelfDefense.expected f =
        some ⟨.notJustifiableDefense, .negated, false⟩) := by
  constructor
  · cases hDom : f.protectedDomain with
    | none =>
      simp [qualifiesArt20DefensePrerequisite, hDom]
    | some dom =>
      simp only [qualifiesArt20DefensePrerequisite, hDom, Option.isSome,
        and_established_iff, true_and]
  · intro hNeg
    simp [evaluateArt20SelfDefense, hNeg]

/-- 定理 4（第20条第2款合取铁律）：在防卫前提成立且非特殊防卫的任意案件中，若**仅**“明显超过必要限度”成立而未“造成重大损害”，或**仅**“造成重大损害”成立而未“明显超过必要限度”，均不构成防卫过当，仍属完整正当防卫且零刑事责任（`noCriminalLiability = .established`）。 -/
theorem art20Para2_excessiveDefense_strictly_conjunctive_singleProng_remains_exempt
    (f : Art20DefenseFacts)
    (hPrereq : qualifiesArt20DefensePrerequisite.expected f = .established)
    (hNotSpecial : f.isSpecialViolentCrime = .negated)
    (hSingleOnly : f.exceedsNecessaryLimitClearly = .negated ∨ f.causesMajorHarm = .negated) :
    qualifiesArt20ExcessiveDefense.expected f = .negated ∧
    evaluateArt20SelfDefense.expected f =
      some ⟨.ordinaryJustifiableDefenseExempt, .established, false⟩ := by
  have hConjNeg : f.exceedsNecessaryLimitClearly.and f.causesMajorHarm = .negated :=
    (and_negated_iff _ _).2 hSingleOnly
  constructor
  · dsimp only [qualifiesArt20ExcessiveDefense]
    rw [hPrereq, hNotSpecial, hConjNeg]
    rfl
  · simp [evaluateArt20SelfDefense, hPrereq, hNotSpecial, hConjNeg]

/-- 定理 5：第20条第2款防卫过当成立及强制“应当减轻或者免除处罚”的充要条件（双要件必须同时 `.established`）。 -/
theorem art20Para2_bothConjunctiveProngs_mandatoryMitigationOrExemption_iff
    (f : Art20DefenseFacts) :
    evaluateArt20SelfDefense.expected f =
      some ⟨.excessiveDefenseMandatoryMitigationOrExemption, .negated, true⟩ ↔
      qualifiesArt20DefensePrerequisite.expected f = .established ∧
      f.isSpecialViolentCrime = .negated ∧
      f.exceedsNecessaryLimitClearly = .established ∧
      f.causesMajorHarm = .established := by
  dsimp only [evaluateArt20SelfDefense]
  cases hPre : qualifiesArt20DefensePrerequisite.expected f <;>
    cases hSp : f.isSpecialViolentCrime <;>
    cases hEx : f.exceedsNecessaryLimitClearly <;>
    cases hHm : f.causesMajorHarm
  all_goals
    try (cases hKind : f.specialViolentCrimeKind <;> simp [FactStatus.and])
    try simp [FactStatus.and]

/-- 定理 6（第20条第3款特殊防卫无过当覆写定理）：对正在进行的行凶、杀人、抢劫、强奸、绑架或其他严重危及人身安全的暴力犯罪采取防卫行为，即便造成不法侵害人伤亡、甚至在形式限度指标上同时标定超过限度与重大损害，第20条第3款一律覆写第2款：既不构成防卫过当，且零刑事责任（与非特殊暴力犯罪在相同伤亡输入下形成严格对比）。 -/
theorem art20Para3_specialDefense_overrides_excessiveDefense_even_on_death
    (dom : ProtectedRightDomain)
    (crime : SpecialDefenseViolentCrime)
    (ex harm death : FactStatus) :
    let specialFacts : Art20DefenseFacts :=
      ⟨some dom, .established, .established, .established,
       .established, some crime, ex, harm, death⟩
    let nonSpecialMaxHarm : Art20DefenseFacts :=
      ⟨some dom, .established, .established, .established,
       .negated, none, .established, .established, .established⟩
    qualifiesArt20ExcessiveDefense.expected specialFacts = .negated ∧
    evaluateArt20SelfDefense.expected specialFacts =
      some ⟨.specialDefenseExempt, .established, false⟩ ∧
    evaluateArt20SelfDefense.expected nonSpecialMaxHarm =
      some ⟨.excessiveDefenseMandatoryMitigationOrExemption, .negated, true⟩ := by
  refine ⟨?_, rfl, rfl⟩
  cases ex <;> cases harm <;> rfl

/-! ## 三、第232至235条及第247条：故意/过失死伤四罪阶梯与刑讯逼供、暴力取证拟制转化从重 -/
/-- 《刑法》第232条至第235条生命健康四罪的主观罪过与行为类型。 -/
@[legal_model, legal_non_action] inductive HomicideInjuryFaultKind where
  | intentionalHomicide
  | negligentCausingDeath
  | intentionalBodilyInjury
  | negligentSeriousInjury
  deriving DecidableEq, Repr

@[legal_model] def homicideInjuryFaultKinds :
    LegalModel (List HomicideInjuryFaultKind) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 232 "1"
        "故意杀人的，处死刑、无期徒刑或者十年以上有期徒刑；情节较轻的，处三年以上十年以下有期徒刑。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 233 "1"
         "过失致人死亡的，处三年以上七年以下有期徒刑；情节较轻的，处三年以下有期徒刑。本法另有规定的，依照规定。",
        .relatedProvision, "第233条过失致人死亡罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 234 "1"
         "故意伤害他人身体的，处三年以下有期徒刑、拘役或者管制。",
        .relatedProvision, "第234条故意伤害罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 235 "1"
         "过失伤害他人致人重伤的，处三年以下有期徒刑或者拘役。本法另有规定的，依照规定。",
        .relatedProvision, "第235条过失致人重伤罪。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第232至235条按故意与过失、剥夺生命与损害健康构建四类基础生命健康犯罪。"
     scopeNote := "第233条、第234条第2款及第235条均设有“本法另有规定的，依照规定”特别法优先条款。" },
   [.intentionalHomicide,
    .negligentCausingDeath,
    .intentionalBodilyInjury,
    .negligentSeriousInjury]⟩

@[legal_model] def homicideInjuryFaultKindTerms :
    LegalModel.EnumerationMapping homicideInjuryFaultKinds :=
  { entries := [
      ("故意杀人的", [.intentionalHomicide]),
      ("过失致人死亡的", [.negligentCausingDeath]),
      ("故意伤害他人身体的", [.intentionalBodilyInjury]),
      ("过失伤害他人致人重伤的", [.negligentSeriousInjury])] }
/-- 《刑法》第232至235条、第238条及第247条涉及的五级人身损害后果阶梯。 -/
@[legal_model, legal_non_action] inductive BodilyHarmSeverity where
  | noCriminalInjury
  | minorInjury
  | disablingOrSeriousInjury
  | cruelMeansSevereDisability
  | victimDeath
  deriving DecidableEq, Repr

@[legal_model] def bodilyHarmSeverities :
    LegalModel (List BodilyHarmSeverity) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 234 "2"
        "犯前款罪，致人重伤的，处三年以上十年以下有期徒刑；致人死亡或者以特别残忍手段致人重伤造成严重残疾的，处十年以上有期徒刑、无期徒刑或者死刑。本法另有规定的，依照规定。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 234 "1"
         "故意伤害他人身体的，处三年以下有期徒刑、拘役或者管制。",
        .relatedProvision, "第234条第1款基础故意伤害对应轻伤后果；轻微伤及以下不单独构成故意伤害罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 247 "1"
         "司法工作人员对犯罪嫌疑人、被告人实行刑讯逼供或者使用暴力逼取证人证言的，处三年以下有期徒刑或者拘役。致人伤残、死亡的，依照本法第二百三十四条、第二百三十二条的规定定罪从重处罚。",
        .relatedProvision, "第247条将未致伤残死亡的刑讯逼供、暴力取证与致人伤残、死亡区分处断。"⟩]
     methods := [.literal, .systematic]
     conclusion := "人身损害后果依次划分为未达轻伤（无刑事伤害）、轻伤、重伤（含致人伤残）、特别残忍手段致重伤造成严重残疾、以及致人死亡五级。"
     scopeNote := "轻伤与重伤、伤残等级的具体临床医学鉴定适用《人体损伤程度鉴定标准》。" },
   [.noCriminalInjury,
    .minorInjury,
    .disablingOrSeriousInjury,
    .cruelMeansSevereDisability,
    .victimDeath]⟩

@[legal_model] def bodilyHarmSeverityTerms :
    LegalModel.EnumerationMapping bodilyHarmSeverities :=
  { entries := [
      ("实行刑讯逼供", [.noCriminalInjury]),
      ("故意伤害他人身体的", [.minorInjury]),
      ("致人重伤的", [.disablingOrSeriousInjury]),
      ("造成严重残疾的", [.cruelMeansSevereDisability]),
      ("致人死亡", [.victimDeath])] }
/-- 《刑法》第247条司法工作人员非法取证的两类法定实行行为。 -/
@[legal_model, legal_non_action] inductive Art247JudicialCoercionMode where
  | extortingConfessionByTorture
  | extractingTestimonyByViolence
  deriving DecidableEq, Repr

@[legal_model] def art247JudicialCoercionModes :
    LegalModel (List Art247JudicialCoercionMode) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 247 "1"
        "司法工作人员对犯罪嫌疑人、被告人实行刑讯逼供或者使用暴力逼取证人证言的，处三年以下有期徒刑或者拘役。致人伤残、死亡的，依照本法第二百三十四条、第二百三十二条的规定定罪从重处罚。"
     methods := [.literal]
     conclusion := "第247条涵盖对犯罪嫌疑人、被告人实行刑讯逼供以及使用暴力逼取证人证言两类司法强制取供取证行为。"
     scopeNote := "行为主体限于司法工作人员。" },
   [.extortingConfessionByTorture,
    .extractingTestimonyByViolence]⟩

@[legal_model] def art247JudicialCoercionModeTerms :
    LegalModel.EnumerationMapping art247JudicialCoercionModes :=
  { entries := [
      ("刑讯逼供", [.extortingConfessionByTorture]),
      ("使用暴力逼取证人证言", [.extractingTestimonyByViolence])] }
/-- 第232至235条及第247条生命健康与司法逼供谱系的五类定罪罪名。 -/
@[legal_model, legal_non_action] inductive HomicideInjuryCharge where
  | art232IntentionalHomicide
  | art233NegligentDeath
  | art234IntentionalInjury
  | art235NegligentSeriousInjury
  | art247TortureOrViolentTestimony
  deriving DecidableEq, Repr

@[legal_model] def homicideInjuryCharges :
    LegalModel (List HomicideInjuryCharge) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 247 "1"
        "司法工作人员对犯罪嫌疑人、被告人实行刑讯逼供或者使用暴力逼取证人证言的，处三年以下有期徒刑或者拘役。致人伤残、死亡的，依照本法第二百三十四条、第二百三十二条的规定定罪从重处罚。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 232 "1"
         "故意杀人的，处死刑、无期徒刑或者十年以上有期徒刑；情节较轻的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "第232条故意杀人罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 233 "1"
         "过失致人死亡的，处三年以上七年以下有期徒刑；情节较轻的，处三年以下有期徒刑。本法另有规定的，依照规定。",
        .relatedProvision, "第233条过失致人死亡罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 234 "1"
         "故意伤害他人身体的，处三年以下有期徒刑、拘役或者管制。",
        .relatedProvision, "第234条故意伤害罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 235 "1"
         "过失伤害他人致人重伤的，处三年以下有期徒刑或者拘役。本法另有规定的，依照规定。",
        .relatedProvision, "第235条过失致人重伤罪。"⟩]
     methods := [.literal, .systematic]
     conclusion := "刑讯逼供或暴力取证未致伤残死亡的定第247条本罪，致人伤残的转定第234条故意伤害罪从重处罚，致人死亡的转定第232条故意杀人罪从重处罚。"
     scopeNote := "转化后直接适用第234条或第232条对应法定刑档位并附加法定从重处罚。" },
   [.art232IntentionalHomicide,
    .art233NegligentDeath,
    .art234IntentionalInjury,
    .art235NegligentSeriousInjury,
    .art247TortureOrViolentTestimony]⟩

@[legal_model] def homicideInjuryChargeTerms :
    LegalModel.EnumerationMapping homicideInjuryCharges :=
  { entries := [
      ("故意杀人的", [.art232IntentionalHomicide]),
      ("过失致人死亡的", [.art233NegligentDeath]),
      ("第二百三十四条", [.art234IntentionalInjury]),
      ("过失伤害他人致人重伤的", [.art235NegligentSeriousInjury]),
      ("实行刑讯逼供", [.art247TortureOrViolentTestimony])] }
/-- 第232至235条生命健康犯罪评价输入。 -/
@[legal_model] structure HomicideInjurySpectrumFacts where
  faultKind : HomicideInjuryFaultKind
  harm : BodilyHarmSeverity
  lighterCircumstances : Bool
  otherSpecialProvisionApplies : Bool
  deriving DecidableEq, Repr

/-- 第232至235条及第247条定罪量刑结果：最终定罪罪名与法定刑幅度。 -/
@[legal_model] structure HomicideInjuryDisposition where
  charge : HomicideInjuryCharge
  band : PersonalRightsSentenceBand
  deriving DecidableEq, Repr

/-- 第247条刑讯逼供罪、暴力取证罪及致伤残死亡拟制转化输入。 -/
@[legal_model] structure Art247TortureFacts where
  isJudicialOfficer : FactStatus
  qualifiedSuspectDefendantOrWitness : FactStatus
  coercionMode : Option Art247JudicialCoercionMode
  harm : BodilyHarmSeverity
  deriving DecidableEq, Repr
/-- 《刑法》第232条、第233条、第234条、第235条四罪定罪与法定刑阶梯模型（含“情节较轻”降档、过失轻伤不入罪门槛及“本法另有规定的，依照规定”特别法分流）。 -/
@[legal_model] def evaluateHomicideInjurySpectrum :
    LegalModel (HomicideInjurySpectrumFacts → Option HomicideInjuryDisposition) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 234 "2"
        "犯前款罪，致人重伤的，处三年以上十年以下有期徒刑；致人死亡或者以特别残忍手段致人重伤造成严重残疾的，处十年以上有期徒刑、无期徒刑或者死刑。本法另有规定的，依照规定。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 232 "1"
         "故意杀人的，处死刑、无期徒刑或者十年以上有期徒刑；情节较轻的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "故意杀人基本档处死刑、无期或十年以上有期徒刑，情节较轻处三至十年有期徒刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 233 "1"
         "过失致人死亡的，处三年以上七年以下有期徒刑；情节较轻的，处三年以下有期徒刑。本法另有规定的，依照规定。",
        .relatedProvision, "过失致人死亡基本档处三至七年有期徒刑，情节较轻处三年以下有期徒刑；本法另有规定的依照规定。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 234 "1"
         "故意伤害他人身体的，处三年以下有期徒刑、拘役或者管制。",
        .relatedProvision, "故意伤害致轻伤处三年以下有期徒刑、拘役或者管制。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 235 "1"
         "过失伤害他人致人重伤的，处三年以下有期徒刑或者拘役。本法另有规定的，依照规定。",
        .relatedProvision, "过失伤害致人重伤处三年以下有期徒刑或者拘役；过失致轻伤不构成犯罪；本法另有规定的依照规定。"⟩]
     methods := [.literal, .systematic]
     conclusion := "故意杀人不论既遂未遂均入第232条（两档：`120..∞`/无期/死刑 vs `36..120`）；故意伤害以轻伤为起点分三档（`0..36`、`36..120`、`120..∞`/无期/死刑）；过失犯罪仅重伤（`0..36`）与死亡（`36..84` 或较轻 `0..36`）入刑，且受特别法条款排除。"
     scopeNote := "当触发“本法另有规定的，依照规定”（如交通肇事、重大责任事故等特别过失或特别转化规定）时，普通条文退让返回 `none`。" },
   fun f =>
     match f.faultKind with
     | .intentionalHomicide =>
       let tier := if f.lighterCircumstances then
         PersonalRightsCustodialTier.threeToTenYearsFixedTerm
       else
         PersonalRightsCustodialTier.tenYearsOrMoreLifeOrDeath
       some ⟨.art232IntentionalHomicide, ⟨tier, .noPropertyPenalty, false, false⟩⟩
     | .negligentCausingDeath =>
       if f.otherSpecialProvisionApplies then none
       else match f.harm with
       | .victimDeath =>
         let tier := if f.lighterCircumstances then
           PersonalRightsCustodialTier.upToThreeYearsFixedTerm
         else
           PersonalRightsCustodialTier.threeToSevenYearsFixedTerm
         some ⟨.art233NegligentDeath, ⟨tier, .noPropertyPenalty, false, false⟩⟩
       | _ => none
     | .intentionalBodilyInjury =>
       match f.harm with
       | .noCriminalInjury => none
       | .minorInjury =>
         some ⟨.art234IntentionalInjury,
           ⟨.upToThreeYearsDetentionOrSurveillance, .noPropertyPenalty, false, false⟩⟩
       | .disablingOrSeriousInjury =>
         if f.otherSpecialProvisionApplies then none
         else some ⟨.art234IntentionalInjury,
           ⟨.threeToTenYearsFixedTerm, .noPropertyPenalty, false, false⟩⟩
       | .cruelMeansSevereDisability | .victimDeath =>
         if f.otherSpecialProvisionApplies then none
         else some ⟨.art234IntentionalInjury,
           ⟨.tenYearsOrMoreLifeOrDeath, .noPropertyPenalty, false, false⟩⟩
     | .negligentSeriousInjury =>
       if f.otherSpecialProvisionApplies then none
       else match f.harm with
       | .disablingOrSeriousInjury | .cruelMeansSevereDisability =>
         some ⟨.art235NegligentSeriousInjury,
           ⟨.upToThreeYearsOrDetention, .noPropertyPenalty, false, false⟩⟩
       | _ => none⟩
/-- 《刑法》第247条刑讯逼供罪、暴力取证罪及致人伤残、死亡法律拟制转化模型：未致伤残死亡处三年以下有期徒刑或拘役；致人伤残转依第234条定故意伤害罪从重处罚；致人死亡转依第232条定故意杀人罪从重处罚。 -/
@[legal_model] def evaluateArt247JudicialTorture :
    LegalModel (Art247TortureFacts → Option HomicideInjuryDisposition) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 247 "1"
        "司法工作人员对犯罪嫌疑人、被告人实行刑讯逼供或者使用暴力逼取证人证言的，处三年以下有期徒刑或者拘役。致人伤残、死亡的，依照本法第二百三十四条、第二百三十二条的规定定罪从重处罚。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 234 "2"
         "犯前款罪，致人重伤的，处三年以上十年以下有期徒刑；致人死亡或者以特别残忍手段致人重伤造成严重残疾的，处十年以上有期徒刑、无期徒刑或者死刑。本法另有规定的，依照规定。",
        .relatedProvision, "致人伤残依第234条第2款对应重伤档或特别残忍严重残疾档定罪从重处罚。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 232 "1"
         "故意杀人的，处死刑、无期徒刑或者十年以上有期徒刑；情节较轻的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "致人死亡依第232条故意杀人罪基本重刑档（死刑、无期或十年以上有期徒刑）定罪从重处罚。"⟩]
     methods := [.literal, .systematic]
     conclusion := "司法工作人员实行刑讯逼供或暴力取证，基础档为 `0..36` 个月；一旦致人伤残或死亡即触发第247条后段法律拟制，强制转化为第234条或第232条且必附加法定从重处罚（`mandatoryHeavierWithinTier = true`）。"
     scopeNote := "非司法工作人员或对象非犯罪嫌疑人、被告人、证人不构成第247条本罪（另核非法拘禁罪或故意伤害罪）。"
     externalFacts := ["行为人司法工作人员身份、对象诉讼身份、逼供取证行为与伤残死亡因果关系。"] },
   fun f =>
     match f.isJudicialOfficer.and f.qualifiedSuspectDefendantOrWitness, f.coercionMode with
     | .established, some _ =>
       match f.harm with
       | .noCriminalInjury | .minorInjury =>
         some ⟨.art247TortureOrViolentTestimony,
           ⟨.upToThreeYearsOrDetention, .noPropertyPenalty, false, false⟩⟩
       | .disablingOrSeriousInjury =>
         some ⟨.art234IntentionalInjury,
           ⟨.threeToTenYearsFixedTerm, .noPropertyPenalty, true, false⟩⟩
       | .cruelMeansSevereDisability =>
         some ⟨.art234IntentionalInjury,
           ⟨.tenYearsOrMoreLifeOrDeath, .noPropertyPenalty, true, false⟩⟩
       | .victimDeath =>
         some ⟨.art232IntentionalHomicide,
           ⟨.tenYearsOrMoreLifeOrDeath, .noPropertyPenalty, true, false⟩⟩
     | _, _ => none⟩
/-- 定理 7：第232至235条故意与过失死伤不对称阶梯定理——证成过失轻伤不构成犯罪（与故意轻伤 `0..36` 个月对比）、过失重伤 `0..36` 个月（与故意重伤 `36..120` 或 `120..∞`/无期/死刑对比）、以及过失致死 `36..84` / `0..36` 个月（与故意杀人 `120..∞`/无期/死刑及情节较轻 `36..120` 个月对比）。 -/
theorem homicideAndInjurySpectrum_intentional_vs_negligent_asymmetry :
    -- 1. 轻伤：故意入罪（0..36个月），过失不构成第235条犯罪
    evaluateHomicideInjurySpectrum.expected
      ⟨.intentionalBodilyInjury, .minorInjury, false, false⟩ =
      some ⟨.art234IntentionalInjury,
        ⟨.upToThreeYearsDetentionOrSurveillance, .noPropertyPenalty, false, false⟩⟩ ∧
    evaluateHomicideInjurySpectrum.expected
      ⟨.negligentSeriousInjury, .minorInjury, false, false⟩ = none ∧
    -- 2. 普通重伤：故意处 36..120 个月，过失仅处 0..36 个月
    evaluateHomicideInjurySpectrum.expected
      ⟨.intentionalBodilyInjury, .disablingOrSeriousInjury, false, false⟩ =
      some ⟨.art234IntentionalInjury,
        ⟨.threeToTenYearsFixedTerm, .noPropertyPenalty, false, false⟩⟩ ∧
    evaluateHomicideInjurySpectrum.expected
      ⟨.negligentSeriousInjury, .disablingOrSeriousInjury, false, false⟩ =
      some ⟨.art235NegligentSeriousInjury,
        ⟨.upToThreeYearsOrDetention, .noPropertyPenalty, false, false⟩⟩ ∧
    -- 3. 致死：故意杀人基本档（≥120个月/无期/死刑）及较轻档（36..120个月）全面高于过失致死基本档（36..84个月）及较轻档（0..36个月）
    evaluateHomicideInjurySpectrum.expected
      ⟨.intentionalHomicide, .victimDeath, false, false⟩ =
      some ⟨.art232IntentionalHomicide,
        ⟨.tenYearsOrMoreLifeOrDeath, .noPropertyPenalty, false, false⟩⟩ ∧
    evaluateHomicideInjurySpectrum.expected
      ⟨.intentionalHomicide, .victimDeath, true, false⟩ =
      some ⟨.art232IntentionalHomicide,
        ⟨.threeToTenYearsFixedTerm, .noPropertyPenalty, false, false⟩⟩ ∧
    evaluateHomicideInjurySpectrum.expected
      ⟨.negligentCausingDeath, .victimDeath, false, false⟩ =
      some ⟨.art233NegligentDeath,
        ⟨.threeToSevenYearsFixedTerm, .noPropertyPenalty, false, false⟩⟩ ∧
    evaluateHomicideInjurySpectrum.expected
      ⟨.negligentCausingDeath, .victimDeath, true, false⟩ =
      some ⟨.art233NegligentDeath,
        ⟨.upToThreeYearsFixedTerm, .noPropertyPenalty, false, false⟩⟩ := by
  decide

/-- 定理 8：第234条故意伤害三阶损害升档与第233、234(2)、235条“本法另有规定的，依照规定”退让规则充要刻画。 -/
theorem art234InjuryThreeTierLadder_iff_and_specialProvision_deference
    (harm : BodilyHarmSeverity) (lighter special : Bool) :
    (evaluateHomicideInjurySpectrum.expected
      ⟨.intentionalBodilyInjury, harm, lighter, special⟩ =
      some ⟨.art234IntentionalInjury,
        ⟨.upToThreeYearsDetentionOrSurveillance, .noPropertyPenalty, false, false⟩⟩ ↔
      harm = .minorInjury) ∧
    (evaluateHomicideInjurySpectrum.expected
      ⟨.intentionalBodilyInjury, harm, lighter, special⟩ =
      some ⟨.art234IntentionalInjury,
        ⟨.threeToTenYearsFixedTerm, .noPropertyPenalty, false, false⟩⟩ ↔
      harm = .disablingOrSeriousInjury ∧ special = false) ∧
    (evaluateHomicideInjurySpectrum.expected
      ⟨.intentionalBodilyInjury, harm, lighter, special⟩ =
      some ⟨.art234IntentionalInjury,
        ⟨.tenYearsOrMoreLifeOrDeath, .noPropertyPenalty, false, false⟩⟩ ↔
      (harm = .cruelMeansSevereDisability ∨ harm = .victimDeath) ∧ special = false) ∧
    (special = true →
      evaluateHomicideInjurySpectrum.expected ⟨.negligentCausingDeath, harm, lighter, special⟩ = none ∧
      evaluateHomicideInjurySpectrum.expected ⟨.negligentSeriousInjury, harm, lighter, special⟩ = none) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · cases harm <;> cases lighter <;> cases special <;> decide
  · cases harm <;> cases lighter <;> cases special <;> decide
  · cases harm <;> cases lighter <;> cases special <;> decide
  · intro hSp
    subst hSp
    cases harm <;> cases lighter <;> decide

/-- 定理 9：第247条刑讯逼供、暴力取证基础档与致伤残（转第234条从重）、致死亡（转第232条从重）的充要条件。 -/
theorem art247JudicialTorture_basic_vs_disabilityDeath_conversion_iff
    (f : Art247TortureFacts) :
    (evaluateArt247JudicialTorture.expected f =
      some ⟨.art247TortureOrViolentTestimony,
        ⟨.upToThreeYearsOrDetention, .noPropertyPenalty, false, false⟩⟩ ↔
      f.isJudicialOfficer = .established ∧
      f.qualifiedSuspectDefendantOrWitness = .established ∧
      f.coercionMode.isSome = true ∧
      (f.harm = .noCriminalInjury ∨ f.harm = .minorInjury)) ∧
    (evaluateArt247JudicialTorture.expected f =
      some ⟨.art234IntentionalInjury,
        ⟨.threeToTenYearsFixedTerm, .noPropertyPenalty, true, false⟩⟩ ↔
      f.isJudicialOfficer = .established ∧
      f.qualifiedSuspectDefendantOrWitness = .established ∧
      f.coercionMode.isSome = true ∧
      f.harm = .disablingOrSeriousInjury) ∧
    (evaluateArt247JudicialTorture.expected f =
      some ⟨.art232IntentionalHomicide,
        ⟨.tenYearsOrMoreLifeOrDeath, .noPropertyPenalty, true, false⟩⟩ ↔
      f.isJudicialOfficer = .established ∧
      f.qualifiedSuspectDefendantOrWitness = .established ∧
      f.coercionMode.isSome = true ∧
      f.harm = .victimDeath) := by
  rcases f with ⟨off, tgt, mode, harm⟩
  refine ⟨?_, ?_, ?_⟩ <;>
    cases off <;> cases tgt <;> cases harm <;>
    (cases mode with | none => decide | some m => cases m <;> decide)
/-! ## 四、第236条、第236条之一、第237条与《法释〔2023〕3号》第1至16条：五段年龄保护网、照护职责竞合桥与网络隔空猥亵 -/
/-- 性侵害犯罪被害人五段法定年龄区间（`< 10`、`10 ≤ age < 14`、`14 ≤ age < 16`、`16 ≤ age < 18`、`≥ 18`）。 -/
@[legal_model, legal_non_action] inductive SexualOffenceAgeBand where
  | underTenChild
  | tenToUnderFourteenChild
  | fourteenToUnderSixteenMinor
  | sixteenToUnderEighteenMinor
  | adultEighteenOrOlder
  deriving DecidableEq, Repr

@[legal_model] def sexualOffenceAgeBands :
    LegalModel (List SexualOffenceAgeBand) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 236 1) "1"
        "对已满十四周岁不满十六周岁的未成年女性负有监护、收养、看护、教育、医疗等特殊职责的人员，与该未成年女性发生性关系的，处三年以下有期徒刑；情节恶劣的，处三年以上十年以下有期徒刑。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 236 "1"
         "以暴力、胁迫或者其他手段强奸妇女的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "第236条第1款强奸成年及已满十四周岁妇女。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 236 "2"
         "奸淫不满十四周岁的幼女的，以强奸论，从重处罚。",
        .relatedProvision, "第236条第2款奸淫不满十四周岁的幼女以强奸论，从重处罚。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 236 "3.5"
         "（五）奸淫不满十周岁的幼女或者造成幼女伤害的；",
        .relatedProvision, "第236条第3款第5项奸淫不满十周岁的幼女直接升入十年以上、无期或死刑。"⟩,
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 1, "2"⟩,
         "强奸已满十四周岁的未成年女性，具有前款第一项、第三项至第六项规定的情形之一，或者致使被害人轻伤、患梅毒、淋病等严重性病的，依照刑法第二百三十六条第一款的规定定罪，从重处罚。"⟩,
        .authoritativeInterpretation, "《法释〔2023〕3号》第1条第2款针对已满十四周岁的未成年女性（不满十八周岁）专门规定从重处罚条件。"⟩]
     methods := [.literal, .systematic]
     conclusion := "刑法第236条、第236条之一、第237条及《法释〔2023〕3号》以10周岁、14周岁、16周岁、18周岁四道精确界限划分五段保护梯度。"
     scopeNote := "“不满N周岁”严格为 `< N`，“已满M周岁不满N周岁”严格为 `M ≤ age ∧ age < N`。" },
   [.underTenChild,
    .tenToUnderFourteenChild,
    .fourteenToUnderSixteenMinor,
    .sixteenToUnderEighteenMinor,
    .adultEighteenOrOlder]⟩

@[legal_model] def sexualOffenceAgeBandTerms :
    LegalModel.EnumerationMapping sexualOffenceAgeBands :=
  { entries := [
      ("不满十周岁的幼女", [.underTenChild]),
      ("不满十四周岁的幼女", [.tenToUnderFourteenChild]),
      ("已满十四周岁不满十六周岁", [.fourteenToUnderSixteenMinor]),
      ("未成年女性", [.sixteenToUnderEighteenMinor]),
      ("强奸妇女的", [.adultEighteenOrOlder])] }
/-- 按被害人实足周岁整数划分性侵害犯罪五段年龄区间（`< 10`、`10..13`、`14..15`、`16..17`、`≥ 18`）。 -/
@[legal_model] def classifySexualOffenceAgeBand :
    LegalModel (Nat → SexualOffenceAgeBand) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 236 "3.5"
        "（五）奸淫不满十周岁的幼女或者造成幼女伤害的；"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 236 "2"
         "奸淫不满十四周岁的幼女的，以强奸论，从重处罚。",
        .relatedProvision, "14周岁分界：不满14周岁为幼女（及儿童）。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 236 1) "1"
         "对已满十四周岁不满十六周岁的未成年女性负有监护、收养、看护、教育、医疗等特殊职责的人员，与该未成年女性发生性关系的，处三年以下有期徒刑；情节恶劣的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "14至16周岁分界：已满14周岁不满16周岁适用照护职责人员性侵罪。"⟩,
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 1, "2"⟩,
         "强奸已满十四周岁的未成年女性，具有前款第一项、第三项至第六项规定的情形之一，或者致使被害人轻伤、患梅毒、淋病等严重性病的，依照刑法第二百三十六条第一款的规定定罪，从重处罚。"⟩,
        .authoritativeInterpretation, "18周岁分界：已满14周岁不满18周岁属未成年女性，已满18周岁属成年妇女。"⟩]
     methods := [.literal, .systematic]
     conclusion := "周岁整数 `< 10`、`< 14`、`< 16`、`< 18` 与 `≥ 18` 构成完备互斥五分区。"
     scopeNote := "周岁按公历生日次日计算实足年龄，由户籍、出生医学证明或骨龄证据核定。" },
   fun age =>
     if age < 10 then .underTenChild
     else if age < 14 then .tenToUnderFourteenChild
     else if age < 16 then .fourteenToUnderSixteenMinor
     else if age < 18 then .sixteenToUnderEighteenMinor
     else .adultEighteenOrOlder⟩
/-- 《法释〔2023〕3号》第16条时间效力门禁：自2023年6月1日（`20230601`）起施行。 -/
@[legal_model] def fashi2023_3TemporallyApplicable :
    LegalModel (Nat → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
        "2023-06-01", 16, "1"⟩,
        "本解释自2023年6月1日起施行。"⟩
     methods := [.literal]
     conclusion := "行为或审理适用时点在 `20230601`（含当日）之后的，适用《法释〔2023〕3号》。"
     scopeNote := "以 `YYYYMMDD` 八位整数表征公历日期；跨法时间溯及力另依《刑法》第12条及司法解释时间效力规定核定。" },
   fun dateYYYYMMDD => decide (20230601 ≤ dateYYYYMMDD)⟩
/-- 《刑法》第236条之一及《法释〔2023〕3号》第15条界定的六类特殊照护职责身份（含具有共同生活关系且事实上负有照顾保护职责人员）。 -/
@[legal_model, legal_non_action] inductive SpecialCareDutyRole where
  | guardianship
  | adoption
  | caretaking
  | education
  | medicalCare
  | cohabitingDeFactoCaregiver
  deriving DecidableEq, Repr

@[legal_model] def specialCareDutyRoles :
    LegalModel (List SpecialCareDutyRole) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
        "2023-06-01", 15, "1"⟩,
        "本解释规定的“负有特殊职责的人员”，是指对未成年人负有监护、收养、看护、教育、医疗等职责的人员，包括与未成年人具有共同生活关系且事实上负有照顾、保护等职责的人员。"⟩
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 236 1) "1"
         "对已满十四周岁不满十六周岁的未成年女性负有监护、收养、看护、教育、医疗等特殊职责的人员，与该未成年女性发生性关系的，处三年以下有期徒刑；情节恶劣的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "刑法第236条之一第1款列明监护、收养、看护、教育、医疗等特殊职责。"⟩]
     methods := [.literal, .systematic]
     conclusion := "负有特殊职责的人员不仅包含法定或职务上的监护、收养、看护、教育、医疗职责人员，亦包含与未成年人具有共同生活关系且事实上负有照顾、保护职责的人员。"
     scopeNote := "继父母、同居伴侣或长期同住亲属事实上承担照顾保护职责的，均落入第六类。" },
   [.guardianship,
    .adoption,
    .caretaking,
    .education,
    .medicalCare,
    .cohabitingDeFactoCaregiver]⟩

@[legal_model] def specialCareDutyRoleTerms :
    LegalModel.EnumerationMapping specialCareDutyRoles :=
  { entries := [
      ("监护", [.guardianship]),
      ("收养", [.adoption]),
      ("看护", [.caretaking]),
      ("教育", [.education]),
      ("医疗", [.medicalCare]),
      ("共同生活关系", [.cohabitingDeFactoCaregiver])] }
/-- 《刑法》第236条第3款第（一）至（六）项处十年以上有期徒刑、无期徒刑或者死刑的六项法定升档情形。 -/
@[legal_model, legal_non_action] inductive Art236AggravationProng where
  | item1_flagrantPlot
  | item2_multipleVictims
  | item3_publicInCrowd
  | item4_gangRapeTwoOrMore
  | item5_underTenOrChildHarm
  | item6_seriousInjuryDeathOrSevere
  deriving DecidableEq, Repr

@[legal_model] def art236AggravationProngs :
    LegalModel (List Art236AggravationProng) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 236 "3"
        "强奸妇女、奸淫幼女，有下列情形之一的，处十年以上有期徒刑、无期徒刑或者死刑："
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 236 "3.1"
         "（一）强奸妇女、奸淫幼女情节恶劣的；",
        .relatedProvision, "第1项强奸妇女、奸淫幼女情节恶劣。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 236 "3.2"
         "（二）强奸妇女、奸淫幼女多人的；",
        .relatedProvision, "第2项强奸妇女、奸淫幼女多人。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 236 "3.3"
         "（三）在公共场所当众强奸妇女、奸淫幼女的；",
        .relatedProvision, "第3项在公共场所当众强奸妇女、奸淫幼女。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 236 "3.4"
         "（四）二人以上轮奸的；",
        .relatedProvision, "第4项二人以上轮奸。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 236 "3.5"
         "（五）奸淫不满十周岁的幼女或者造成幼女伤害的；",
        .relatedProvision, "第5项奸淫不满十周岁的幼女或者造成幼女伤害。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 236 "3.6"
         "（六）致使被害人重伤、死亡或者造成其他严重后果的。",
        .relatedProvision, "第6项致使被害人重伤、死亡或者造成其他严重后果。"⟩]
     methods := [.literal]
     conclusion := "六项加重情形任一具备即升入十年以上有期徒刑、无期徒刑或者死刑。"
     scopeNote := "针对未成年被害人时，《法释〔2023〕3号》第2至4条进一步细化第1、5、6项认定标准。" },
   [.item1_flagrantPlot,
    .item2_multipleVictims,
    .item3_publicInCrowd,
    .item4_gangRapeTwoOrMore,
    .item5_underTenOrChildHarm,
    .item6_seriousInjuryDeathOrSevere]⟩

@[legal_model] def art236AggravationProngTerms :
    LegalModel.EnumerationMapping art236AggravationProngs :=
  { entries := [
      ("情节恶劣的", [.item1_flagrantPlot]),
      ("奸淫幼女多人的", [.item2_multipleVictims]),
      ("在公共场所当众", [.item3_publicInCrowd]),
      ("二人以上轮奸的", [.item4_gangRapeTwoOrMore]),
      ("造成幼女伤害的", [.item5_underTenOrChildHarm]),
      ("致使被害人重伤、死亡", [.item6_seriousInjuryDeathOrSevere])] }
/-- 《刑法》第237条第3款第（一）至（四）项猥亵儿童处五年以上有期徒刑的四项法定升档情形。 -/
@[legal_model, legal_non_action] inductive Art237ChildMolestationProng where
  | item1_multipleOrRepeated
  | item2_mobOrPublicFlagrant
  | item3_childHarmOrSevereConsequence
  | item4_flagrantMeansOrPlot
  deriving DecidableEq, Repr

@[legal_model] def art237ChildMolestationProngs :
    LegalModel (List Art237ChildMolestationProng) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 237 "3"
        "猥亵儿童的，处五年以下有期徒刑；有下列情形之一的，处五年以上有期徒刑："
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 237 "3.1"
         "（一）猥亵儿童多人或者多次的；",
        .relatedProvision, "第1项猥亵儿童多人或者多次。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 237 "3.2"
         "（二）聚众猥亵儿童的，或者在公共场所当众猥亵儿童，情节恶劣的；",
        .relatedProvision, "第2项聚众猥亵儿童，或者在公共场所当众猥亵儿童，情节恶劣。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 237 "3.3"
         "（三）造成儿童伤害或者其他严重后果的；",
        .relatedProvision, "第3项造成儿童伤害或者其他严重后果。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 237 "3.4"
         "（四）猥亵手段恶劣或者有其他恶劣情节的。",
        .relatedProvision, "第4项猥亵手段恶劣或者有其他恶劣情节。"⟩]
     methods := [.literal]
     conclusion := "猥亵儿童具备四项法定情形之一的，由五年以下有期徒刑（`0..60` 个月）升入五年以上有期徒刑（`60..180` 个月）。"
     scopeNote := "《法释〔2023〕3号》第7、8条明确轻伤以上、自残自杀、侵入性猥亵、制作传播隐私影像胁迫等分别归入第3、4项。" },
   [.item1_multipleOrRepeated,
    .item2_mobOrPublicFlagrant,
    .item3_childHarmOrSevereConsequence,
    .item4_flagrantMeansOrPlot]⟩

@[legal_model] def art237ChildMolestationProngTerms :
    LegalModel.EnumerationMapping art237ChildMolestationProngs :=
  { entries := [
      ("猥亵儿童多人或者多次的", [.item1_multipleOrRepeated]),
      ("聚众猥亵儿童的", [.item2_mobOrPublicFlagrant]),
      ("造成儿童伤害或者其他严重后果", [.item3_childHarmOrSevereConsequence]),
      ("猥亵手段恶劣", [.item4_flagrantMeansOrPlot])] }
/-- 性侵害与猥亵犯罪（含网络直播竞合、致轻伤以上竞合）的六类定罪处断罪名路由。 -/
@[legal_model, legal_non_action] inductive SexualOffenceChargeRoute where
  | art236RapeOrChildRape
  | art236_1CareDutySexualAssault
  | art237ForcibleIndecency
  | art237ChildMolestation
  | art365OrganizingObscenePerformanceHeavier
  | art234Or232InjuryHomicideHeavier
  deriving DecidableEq, Repr

@[legal_model] def sexualOffenceChargeRoutes :
    LegalModel (List SexualOffenceChargeRoute) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
        "2023-06-01", 9, "2"⟩,
        "胁迫、诱骗未成年人通过网络直播方式实施前款行为，同时符合刑法第二百三十七条、第三百六十五条的规定，构成强制猥亵罪、猥亵儿童罪、组织淫秽表演罪的，依照处罚较重的规定定罪处罚。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 5, "1"⟩,
         "对已满十四周岁不满十六周岁的未成年女性负有特殊职责的人员，与该未成年女性发生性关系，具有下列情形之一的，应当认定为刑法第二百三十六条之一规定的“情节恶劣”："⟩,
        .authoritativeInterpretation, "刑法第236条之一负有照护职责人员性侵罪。"⟩,
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 6, "1"⟩,
         "对已满十四周岁的未成年女性负有特殊职责的人员，利用优势地位或者被害人孤立无援的境地，迫使被害人与其发生性关系的，依照刑法第二百三十六条的规定，以强奸罪定罪处罚。"⟩,
        .authoritativeInterpretation, "利用优势地位或孤立无援迫使发生性关系以强奸罪定罪处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 9, "1"⟩,
         "胁迫、诱骗未成年人通过网络视频聊天或者发送视频、照片等方式，暴露身体隐私部位或者实施淫秽行为，符合刑法第二百三十七条规定的，以强制猥亵罪或者猥亵儿童罪定罪处罚。"⟩,
        .authoritativeInterpretation, "网络隔空猥亵分别以强制猥亵罪或者猥亵儿童罪定罪处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 10, "1"⟩,
         "实施猥亵未成年人犯罪，造成被害人轻伤以上后果，同时符合刑法第二百三十四条或者第二百三十二条的规定，构成故意伤害罪、故意杀人罪的，依照处罚较重的规定定罪处罚。"⟩,
        .authoritativeInterpretation, "猥亵未成年人致轻伤以上同时构成故意伤害罪、故意杀人罪的择一重处断。"⟩]
     methods := [.literal, .systematic]
     conclusion := "覆盖强奸罪、负有照护职责人员性侵罪、强制猥亵罪、猥亵儿童罪，以及网络直播触犯组织淫秽表演罪或致伤亡触犯故意伤害/故意杀人罪时的择一重路由。"
     scopeNote := "择一重罪名仅在竞合之罪法定刑重于原猥亵罪档位时夺取定罪主导权。" },
   [.art236RapeOrChildRape,
    .art236_1CareDutySexualAssault,
    .art237ForcibleIndecency,
    .art237ChildMolestation,
    .art365OrganizingObscenePerformanceHeavier,
    .art234Or232InjuryHomicideHeavier]⟩

@[legal_model] def sexualOffenceChargeRouteTerms :
    LegalModel.EnumerationMapping sexualOffenceChargeRoutes :=
  { entries := [
      ("以强奸罪定罪处罚", [.art236RapeOrChildRape]),
      ("刑法第二百三十六条之一", [.art236_1CareDutySexualAssault]),
      ("强制猥亵罪", [.art237ForcibleIndecency]),
      ("猥亵儿童罪", [.art237ChildMolestation]),
      ("组织淫秽表演罪", [.art365OrganizingObscenePerformanceHeavier]),
      ("故意伤害罪、故意杀人罪", [.art234Or232InjuryHomicideHeavier])] }
/-- 第236条、第236条之一与《法释〔2023〕3号》第1至6、15条性侵案件事实输入。 -/
@[legal_model] structure SexualAssaultCaseFacts where
  sexualIntercourseEstablished : FactStatus
  victimIsFemale : FactStatus
  victimAgeYears : Nat
  forcedOrCoercedMeans : FactStatus
  careDutyRole : Option SpecialCareDutyRole
  exploitedDominanceOrHelplessness : FactStatus
  hasArt1SpecialEnhancementPlot : Bool
  hasArt236Para3StatutoryProng : Bool
  hasFashi2023Art2FlagrantPlot : Bool
  hasFashi2023Art5CareDutyFlagrantPlot : Bool
  causedMinorInjuryOrSeriousSTD : Bool
  causedHIVInfection : Bool
  causedOtherSeriousInjuryOrDeath : Bool
  deriving DecidableEq, Repr

/-- 性侵害与猥亵案件定罪量刑结果：定罪路由与法定刑幅度。 -/
@[legal_model] structure SexualOffenceDisposition where
  route : SexualOffenceChargeRoute
  band : PersonalRightsSentenceBand
  deriving DecidableEq, Repr
/-- 《刑法》第236条、第236条之一联读《法释〔2023〕3号》第1至6、15条完整定罪与升档模型：覆盖幼女不问同意一律从重、不满10周岁与幼女轻伤/严重性病直升十年以上、艾滋病感染认定重伤、14至15周岁照护职责入罪及利用优势地位/暴力向强奸罪择一重竞合。 -/
@[legal_model] def evaluateArt236And236_1SexualAssault :
    LegalModel (SexualAssaultCaseFacts → Option SexualOffenceDisposition) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 236 1) "2"
        "有前款行为，同时又构成本法第二百三十六条规定之罪的，依照处罚较重的规定定罪处罚。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 236 "1"
         "以暴力、胁迫或者其他手段强奸妇女的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "强奸妇女处三年以上十年以下有期徒刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 236 "2"
         "奸淫不满十四周岁的幼女的，以强奸论，从重处罚。",
        .relatedProvision, "奸淫不满十四周岁的幼女以强奸论，从重处罚。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 236 "3"
         "强奸妇女、奸淫幼女，有下列情形之一的，处十年以上有期徒刑、无期徒刑或者死刑：",
        .relatedProvision, "第236条第3款加重档处十年以上有期徒刑、无期徒刑或者死刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 236 1) "1"
         "对已满十四周岁不满十六周岁的未成年女性负有监护、收养、看护、教育、医疗等特殊职责的人员，与该未成年女性发生性关系的，处三年以下有期徒刑；情节恶劣的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "照护职责人员与14至16周岁未成年女性发生性关系处三年以下，情节恶劣处三至十年。"⟩,
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 1, "1"⟩,
         "奸淫幼女的，依照刑法第二百三十六条第二款的规定从重处罚。具有下列情形之一的，应当适用较重的从重处罚幅度："⟩,
        .authoritativeInterpretation, "奸淫幼女具六类情形之一的适用较重的从重处罚幅度；强奸已满14周岁未成年女性具法定情形或致轻伤/严重性病的从重处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 2, "1"⟩,
         "强奸已满十四周岁的未成年女性或者奸淫幼女，具有下列情形之一的，应当认定为刑法第二百三十六条第三款第一项规定的“强奸妇女、奸淫幼女情节恶劣”："⟩,
        .authoritativeInterpretation, "《法释〔2023〕3号》第2条细化未成年女性强奸/奸淫“情节恶劣”八类升档情形。"⟩,
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 3, "1"⟩,
         "奸淫幼女，具有下列情形之一的，应当认定为刑法第二百三十六条第三款第五项规定的“造成幼女伤害”："⟩,
        .authoritativeInterpretation, "《法释〔2023〕3号》第3条明确致使幼女轻伤或患梅毒、淋病等严重性病属于第236条第3款第5项“造成幼女伤害”。"⟩,
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 4, "1"⟩,
         "强奸已满十四周岁的未成年女性或者奸淫幼女，致使其感染艾滋病病毒的，应当认定为刑法第二百三十六第三款第六项规定的“致使被害人重伤”。"⟩,
        .authoritativeInterpretation, "《法释〔2023〕3号》第4条明确致使未成年女性感染艾滋病病毒属于第236条第3款第6项“致使被害人重伤”。"⟩,
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 5, "1"⟩,
         "对已满十四周岁不满十六周岁的未成年女性负有特殊职责的人员，与该未成年女性发生性关系，具有下列情形之一的，应当认定为刑法第二百三十六条之一规定的“情节恶劣”："⟩,
        .authoritativeInterpretation, "《法释〔2023〕3号》第5条明确第236条之一“情节恶劣”包含长期、多人、感染HIV或严重性病、传播隐私影像暴露身份。"⟩,
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 6, "1"⟩,
         "对已满十四周岁的未成年女性负有特殊职责的人员，利用优势地位或者被害人孤立无援的境地，迫使被害人与其发生性关系的，依照刑法第二百三十六条的规定，以强奸罪定罪处罚。"⟩,
        .authoritativeInterpretation, "《法释〔2023〕3号》第6条明确特殊职责人员利用优势地位或孤立无援迫使已满14周岁未成年女性发生性关系的定强奸罪。"⟩]
     methods := [.literal, .systematic]
     conclusion := "五段年龄与特殊职责、强制/优势地位压迫构成严密梯次：`< 10` 直接入十年以上重刑档；`10..13` 不问同意入强奸罪从重且轻伤/严重性病即升十年以上；`14..15` 无强制但有特殊职责入第236条之一，一旦兼具暴力胁迫或优势地位压迫即依第236条之一第2款与解释第6条转入强奸罪；`16..17` 自愿不入第236条之一，但受优势地位压迫仍入强奸罪。"
     scopeNote := "本模型聚焦第236条与第236条之一针对女性被害人的分则构成；男性被害人遭受性侵害归入第237条强制猥亵罪或猥亵儿童罪核定。"
     externalFacts := ["被害人实足周岁、特殊照护职责关系、强制或利用优势地位事实、性病/HIV及损伤鉴定意见。"] },
   fun f =>
     match f.sexualIntercourseEstablished.and f.victimIsFemale with
     | .established =>
       match classifySexualOffenceAgeBand.expected f.victimAgeYears with
       | .underTenChild =>
         some ⟨.art236RapeOrChildRape,
           ⟨.tenYearsOrMoreLifeOrDeath, .noPropertyPenalty, true, f.hasArt1SpecialEnhancementPlot⟩⟩
       | .tenToUnderFourteenChild =>
         let escalates :=
           f.hasArt236Para3StatutoryProng || f.hasFashi2023Art2FlagrantPlot ||
           f.causedMinorInjuryOrSeriousSTD || f.causedHIVInfection ||
           f.causedOtherSeriousInjuryOrDeath
         let tier := if escalates then
           PersonalRightsCustodialTier.tenYearsOrMoreLifeOrDeath
         else
           PersonalRightsCustodialTier.threeToTenYearsFixedTerm
         some ⟨.art236RapeOrChildRape,
           ⟨tier, .noPropertyPenalty, true, f.hasArt1SpecialEnhancementPlot⟩⟩
       | .fourteenToUnderSixteenMinor =>
         let careDominanceRape :=
           match f.careDutyRole with
           | some _ => f.exploitedDominanceOrHelplessness
           | none => .negated
         match f.forcedOrCoercedMeans.or careDominanceRape with
         | .established =>
           let escalates :=
             f.hasArt236Para3StatutoryProng || f.hasFashi2023Art2FlagrantPlot ||
             f.causedHIVInfection || f.causedOtherSeriousInjuryOrDeath
           let tier := if escalates then
             PersonalRightsCustodialTier.tenYearsOrMoreLifeOrDeath
           else
             PersonalRightsCustodialTier.threeToTenYearsFixedTerm
           let heavier := f.hasArt1SpecialEnhancementPlot || f.causedMinorInjuryOrSeriousSTD
           some ⟨.art236RapeOrChildRape,
             ⟨tier, .noPropertyPenalty, heavier, false⟩⟩
         | .negated =>
           match f.careDutyRole with
           | some _ =>
             let flagrant :=
               f.hasFashi2023Art5CareDutyFlagrantPlot ||
               f.causedMinorInjuryOrSeriousSTD || f.causedHIVInfection ||
               f.causedOtherSeriousInjuryOrDeath
             let tier := if flagrant then
               PersonalRightsCustodialTier.threeToTenYearsFixedTerm
             else
               PersonalRightsCustodialTier.upToThreeYearsFixedTerm
             some ⟨.art236_1CareDutySexualAssault,
               ⟨tier, .noPropertyPenalty, false, false⟩⟩
           | none => none
         | .undetermined => none
       | .sixteenToUnderEighteenMinor =>
         let careDominanceRape :=
           match f.careDutyRole with
           | some _ => f.exploitedDominanceOrHelplessness
           | none => .negated
         match f.forcedOrCoercedMeans.or careDominanceRape with
         | .established =>
           let escalates :=
             f.hasArt236Para3StatutoryProng || f.hasFashi2023Art2FlagrantPlot ||
             f.causedHIVInfection || f.causedOtherSeriousInjuryOrDeath
           let tier := if escalates then
             PersonalRightsCustodialTier.tenYearsOrMoreLifeOrDeath
           else
             PersonalRightsCustodialTier.threeToTenYearsFixedTerm
           let heavier := f.hasArt1SpecialEnhancementPlot || f.causedMinorInjuryOrSeriousSTD
           some ⟨.art236RapeOrChildRape,
             ⟨tier, .noPropertyPenalty, heavier, false⟩⟩
         | _ => none
       | .adultEighteenOrOlder =>
         match f.forcedOrCoercedMeans with
         | .established =>
           let escalates :=
             f.hasArt236Para3StatutoryProng || f.causedHIVInfection ||
             f.causedOtherSeriousInjuryOrDeath
           let tier := if escalates then
             PersonalRightsCustodialTier.tenYearsOrMoreLifeOrDeath
           else
             PersonalRightsCustodialTier.threeToTenYearsFixedTerm
           some ⟨.art236RapeOrChildRape,
             ⟨tier, .noPropertyPenalty, false, false⟩⟩
         | _ => none
     | _ => none⟩
/-- 第237条强制猥亵、猥亵儿童与《法释〔2023〕3号》第7至10条（含网络隔空猥亵、直播竞合、致伤亡竞合）案件事实输入。 -/
@[legal_model] structure Art237MolestationFacts where
  victimAgeYears : Nat
  physicalMolestationEstablished : FactStatus
  coercedOrLuredRemoteOnlineExposure : FactStatus
  coerciveMeansForNonChild : FactStatus
  hasMobOrPublicOrOtherFlagrant : Bool
  hasChildMultipleOrRepeated : Bool
  causedChildMinorInjurySelfHarmOrSuicide : Bool
  hasPenetrativeOrVideoCoercionMeans : Bool
  viaOnlineLivestreamConstitutingArt365Heavier : Bool
  constitutesHeavierArt234Or232OnInjuryDeath : Bool
  heavierInjuryHomicideTier : Option PersonalRightsCustodialTier
  deriving DecidableEq, Repr
/-- 《刑法》第237条第1至3款联读《法释〔2023〕3号》第7至10条猥亵犯罪定罪升档模型：涵盖线下接触猥亵与网络视频聊天/发送照片视频“隔空猥亵”入罪、儿童四类法定升档（`0..60` 个月升 `60..180` 个月）、网络直播触犯第365条择一重及致轻伤以上触犯第234/232条择一重。 -/
@[legal_model] def evaluateArt237MolestationAndOnline :
    LegalModel (Art237MolestationFacts → Option SexualOffenceDisposition) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 237 "3"
        "猥亵儿童的，处五年以下有期徒刑；有下列情形之一的，处五年以上有期徒刑："
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 237 "1"
         "以暴力、胁迫或者其他方法强制猥亵他人或者侮辱妇女的，处五年以下有期徒刑或者拘役。",
        .relatedProvision, "强制猥亵他人或者侮辱妇女处五年以下有期徒刑或者拘役。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 237 "2"
         "聚众或者在公共场所当众犯前款罪的，或者有其他恶劣情节的，处五年以上有期徒刑。",
        .relatedProvision, "聚众、公共场所当众或有其他恶劣情节处五年以上有期徒刑。"⟩,
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 7, "1"⟩,
         "猥亵儿童，具有下列情形之一的，应当认定为刑法第二百三十七条第三款第三项规定的“造成儿童伤害或者其他严重后果”："⟩,
        .authoritativeInterpretation, "猥亵儿童致轻伤以上或致儿童自残、自杀属于第237条第3款第3项“造成儿童伤害或者其他严重后果”。"⟩,
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 8, "1"⟩,
         "猥亵儿童，具有下列情形之一的，应当认定为刑法第二百三十七条第三款第四项规定的“猥亵手段恶劣或者有其他恶劣情节”："⟩,
        .authoritativeInterpretation, "侵入性猥亵、严重摧残凌辱、制作传播隐私影像或以此胁迫属于第237条第3款第4项“猥亵手段恶劣或者有其他恶劣情节”。"⟩,
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 9, "1"⟩,
         "胁迫、诱骗未成年人通过网络视频聊天或者发送视频、照片等方式，暴露身体隐私部位或者实施淫秽行为，符合刑法第二百三十七条规定的，以强制猥亵罪或者猥亵儿童罪定罪处罚。"⟩,
        .authoritativeInterpretation, "胁迫、诱骗未成年人通过网络视频聊天或发送视频照片暴露隐私部位或实施淫秽行为的，定强制猥亵罪或猥亵儿童罪。"⟩,
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 9, "2"⟩,
         "胁迫、诱骗未成年人通过网络直播方式实施前款行为，同时符合刑法第二百三十七条、第三百六十五条的规定，构成强制猥亵罪、猥亵儿童罪、组织淫秽表演罪的，依照处罚较重的规定定罪处罚。"⟩,
        .authoritativeInterpretation, "通过网络直播实施隔空猥亵同时构成组织淫秽表演罪的，依照处罚较重的规定定罪处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 10, "1"⟩,
         "实施猥亵未成年人犯罪，造成被害人轻伤以上后果，同时符合刑法第二百三十四条或者第二百三十二条的规定，构成故意伤害罪、故意杀人罪的，依照处罚较重的规定定罪处罚。"⟩,
        .authoritativeInterpretation, "猥亵未成年人致轻伤以上同时构成故意伤害罪、故意杀人罪的，依照处罚较重的规定定罪处罚。"⟩]
     methods := [.literal, .systematic]
     conclusion := "不满14周岁儿童无论接触猥亵或受胁迫诱骗网络隔空暴露隐私，均定猥亵儿童罪（`0..60` 个月，不含拘役；具四项加重情节之一升入 `60..180` 个月）；14至17周岁未成年人受网络隔空胁迫诱骗或强制猥亵的定强制猥亵罪；成年人仅线下强制猥亵入本模型。"
     scopeNote := "第9条隔空猥亵明文针对“未成年人”（`< 18` 周岁）。"
     externalFacts := ["被害人年龄、接触或网络隔空胁迫诱骗电子证据、伤情或自残自杀后果及直播组织事实。"] },
   fun f =>
     let isChild := f.victimAgeYears < 14
     let isMinor := f.victimAgeYears < 18
     let conductOk :=
       if isChild then
         f.physicalMolestationEstablished.or f.coercedOrLuredRemoteOnlineExposure
       else if isMinor then
         (f.physicalMolestationEstablished.and f.coerciveMeansForNonChild).or
           f.coercedOrLuredRemoteOnlineExposure
       else
         f.physicalMolestationEstablished.and f.coerciveMeansForNonChild
     match conductOk with
     | .established =>
       if isMinor && f.constitutesHeavierArt234Or232OnInjuryDeath then
         match f.heavierInjuryHomicideTier with
         | some hTier =>
           some ⟨.art234Or232InjuryHomicideHeavier,
             ⟨hTier, .noPropertyPenalty, false, false⟩⟩
         | none => none
       else if isMinor && f.viaOnlineLivestreamConstitutingArt365Heavier then
         some ⟨.art365OrganizingObscenePerformanceHeavier,
           ⟨.threeToTenYearsFixedTerm, .mandatoryFine, false, false⟩⟩
       else if isChild then
         let aggravated :=
           f.hasChildMultipleOrRepeated || f.hasMobOrPublicOrOtherFlagrant ||
           f.causedChildMinorInjurySelfHarmOrSuicide || f.hasPenetrativeOrVideoCoercionMeans
         let tier := if aggravated then
           PersonalRightsCustodialTier.fiveToFifteenYearsFixedTerm
         else
           PersonalRightsCustodialTier.upToFiveYearsFixedTerm
         some ⟨.art237ChildMolestation,
           ⟨tier, .noPropertyPenalty, false, false⟩⟩
       else
         let tier := if f.hasMobOrPublicOrOtherFlagrant then
           PersonalRightsCustodialTier.fiveToFifteenYearsFixedTerm
         else
           PersonalRightsCustodialTier.upToFiveYearsOrDetention
         some ⟨.art237ForcibleIndecency,
           ⟨tier, .noPropertyPenalty, false, false⟩⟩
     | _ => none⟩
/-- 《法释〔2023〕3号》第11至14条涉未成年人性侵附随量刑限制、从业禁止与民事心理康复赔偿输入。 -/
@[legal_model] structure Fashi2023CollateralFacts where
  actorAgeYears : Nat
  victimAgeYears : Nat
  isRapeOffence : Bool
  pleadedGuiltyAndAcceptedPunishment : Bool
  exceptionallyGrantedProbation : Bool
  usedOccupationalConvenience : Bool
  causedPersonalHarm : Bool
  documentedPsychTreatmentNeeded : Bool
  deriving DecidableEq, Repr

/-- 《法释〔2023〕3号》第11至14条四项附随法律后果输出。 -/
@[legal_model] structure Fashi2023CollateralOutcome where
  strictPleaLeniencyScrutiny : Bool
  probationGenerallyBarred : Bool
  minorVenueRestrainingOrderEligible : Bool
  mandatoryOccupationalProhibition : Bool
  medicalAndRehabDamagesRequired : Bool
  psychRehabIncludedInReasonableCosts : Bool
  deriving DecidableEq, Repr
/-- 《法释〔2023〕3号》第11条至第14条涉未成年人强奸、猥亵附随规则：成年被告人（`≥ 18`）认罪认罚从严把握从宽、强奸未成年人一般不适用缓刑（宣告缓刑的可同时宣告禁止进入中小学幼儿园等场所禁止令）、利用职业便利必依法适用从业禁止、以及精神心理治疗和康复费用计入合理赔偿范围。 -/
@[legal_model] def evaluateFashi2023_3CollateralRules :
    LegalModel (Fashi2023CollateralFacts → Fashi2023CollateralOutcome) :=
  ⟨{ source := ⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
        "2023-06-01", 14, "2"⟩,
        "根据鉴定意见、医疗诊断书等证明需要对未成年人进行精神心理治疗和康复，所需的相关费用，应当认定为前款规定的合理费用。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 11, "1"⟩,
         "强奸、猥亵未成年人的成年被告人认罪认罚的，是否从宽处罚及从宽幅度应当从严把握。"⟩,
        .authoritativeInterpretation, "第11条强奸、猥亵未成年人的成年被告人认罪认罚从宽应当从严把握。"⟩,
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 12, "1"⟩,
         "对强奸未成年人的成年被告人判处刑罚时，一般不适用缓刑。"⟩,
        .authoritativeInterpretation, "第12条第1款对强奸未成年人的成年被告人一般不适用缓刑。"⟩,
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 12, "2"⟩,
         "对于判处刑罚同时宣告缓刑的，可以根据犯罪情况，同时宣告禁止令，禁止犯罪分子在缓刑考验期限内从事与未成年人有关的工作、活动，禁止其进入中小学校、幼儿园及其他未成年人集中的场所。确因本人就学、居住等原因，经执行机关批准的除外。"⟩,
        .authoritativeInterpretation, "第12条第2款宣告缓刑的可同时宣告禁止从事未成年人相关工作活动及禁止进入未成年人集中场所。"⟩,
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 13, "1"⟩,
         "对于利用职业便利实施强奸、猥亵未成年人等犯罪的，人民法院应当依法适用从业禁止。"⟩,
        .authoritativeInterpretation, "第13条利用职业便利实施强奸、猥亵未成年人等犯罪的应当依法适用从业禁止。"⟩,
       ⟨⟨⟨.pending "fashi_2023_3" "最高人民法院、最高人民检察院关于办理强奸、猥亵未成年人刑事案件适用法律若干问题的解释",
         "2023-06-01", 14, "1"⟩,
         "对未成年人实施强奸、猥亵等犯罪造成人身损害的，应当赔偿医疗费、护理费、交通费、营养费、住院伙食补助费等为治疗和康复支付的合理费用，以及因误工减少的收入。"⟩,
        .authoritativeInterpretation, "第14条第1款造成人身损害的应当赔偿医疗费、护理费、交通费、营养费、住院伙食补助费及误工减少收入。"⟩]
     methods := [.literal, .systematic]
     conclusion := "当被害人不满18周岁时，成年被告人（`≥ 18`）触发第11条认罪认罚从严审查及第12条第1款强奸案一般禁缓刑；利用职业便利必触发第13条从业禁止；经鉴定或诊断证明需精神心理治疗和康复的费用依法纳入第14条人身损害合理赔偿费用。"
     scopeNote := "被害人已满18周岁的不适用《法释〔2023〕3号》未成年人专项附随规则。" },
   fun f =>
     let victimIsMinor := decide (f.victimAgeYears < 18)
     let actorIsAdult := decide (18 ≤ f.actorAgeYears)
     { strictPleaLeniencyScrutiny :=
         victimIsMinor && actorIsAdult && f.pleadedGuiltyAndAcceptedPunishment
       probationGenerallyBarred :=
         victimIsMinor && actorIsAdult && f.isRapeOffence
       minorVenueRestrainingOrderEligible :=
         victimIsMinor && f.exceptionallyGrantedProbation
       mandatoryOccupationalProhibition :=
         victimIsMinor && f.usedOccupationalConvenience
       medicalAndRehabDamagesRequired :=
         victimIsMinor && f.causedPersonalHarm
       psychRehabIncludedInReasonableCosts :=
         victimIsMinor && f.causedPersonalHarm && f.documentedPsychTreatmentNeeded }⟩
/-- 定理 10：性侵害被害人五段年龄划分充要定理、9/10、13/14、15/16、17/18 周岁精确边界及《法释〔2023〕3号》施行日边界。 -/
theorem victimAgeFiveBandClassification_iff_and_exact_boundaries (age : Nat) :
    (classifySexualOffenceAgeBand.expected age = .underTenChild ↔ age < 10) ∧
    (classifySexualOffenceAgeBand.expected age = .tenToUnderFourteenChild ↔ 10 ≤ age ∧ age < 14) ∧
    (classifySexualOffenceAgeBand.expected age = .fourteenToUnderSixteenMinor ↔ 14 ≤ age ∧ age < 16) ∧
    (classifySexualOffenceAgeBand.expected age = .sixteenToUnderEighteenMinor ↔ 16 ≤ age ∧ age < 18) ∧
    (classifySexualOffenceAgeBand.expected age = .adultEighteenOrOlder ↔ 18 ≤ age) ∧
    classifySexualOffenceAgeBand.expected 9 = .underTenChild ∧
    classifySexualOffenceAgeBand.expected 10 = .tenToUnderFourteenChild ∧
    classifySexualOffenceAgeBand.expected 13 = .tenToUnderFourteenChild ∧
    classifySexualOffenceAgeBand.expected 14 = .fourteenToUnderSixteenMinor ∧
    classifySexualOffenceAgeBand.expected 15 = .fourteenToUnderSixteenMinor ∧
    classifySexualOffenceAgeBand.expected 16 = .sixteenToUnderEighteenMinor ∧
    classifySexualOffenceAgeBand.expected 17 = .sixteenToUnderEighteenMinor ∧
    classifySexualOffenceAgeBand.expected 18 = .adultEighteenOrOlder ∧
    fashi2023_3TemporallyApplicable.expected 20230600 = false ∧
    fashi2023_3TemporallyApplicable.expected 20230601 = true := by
  refine ⟨?_, ?_, ?_, ?_, ?_, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩ <;>
  · by_cases h10 : age < 10 <;>
      by_cases h14 : age < 14 <;>
      by_cases h16 : age < 16 <;>
      by_cases h18 : age < 18 <;>
      simp [classifySexualOffenceAgeBand, h10, h14, h16, h18] <;>
      omega

/-- 定理 11（幼女保护铁律与 14 周岁轻伤/性病 vs 艾滋病升档分水岭）：
1. 不满 14 周岁幼女即便无暴力胁迫（`forcedOrCoercedMeans = .negated`）一律构成强奸罪且必从重处罚；
2. 不满 10 周岁（9 周岁 vs 10 周岁）无需任何伤害或恶劣情节即直升第236条第3款（`≥ 120` 个月/无期/死刑）；
3. 致使幼女（`< 14`）轻伤或患严重性病依《法释〔2023〕3号》第3条直升第236条第3款（`≥ 120` 个月/无期/死刑），而致使 `14..17` 周岁未成年女性轻伤或患严重性病依第1条第2款留在第1款 `36..120` 个月内从重处罚；但致使感染艾滋病病毒依第4条对 `< 14` 与 `14..17` 均认定重伤并直升 `≥ 120` 个月/无期/死刑。 -/
theorem art236RapeAndChildRape_consentIrrelevance_under10_and_fashi2023_3_escalation_iff :
    -- (a) 9周岁无强制无伤情：直接升入 ≥120个月/无期/死刑；10周岁无伤情无加重：36..120个月且必从重处罚
    evaluateArt236And236_1SexualAssault.expected
      ⟨.established, .established, 9, .negated, none, .negated, false, false, false, false, false, false, false⟩ =
      some ⟨.art236RapeOrChildRape, ⟨.tenYearsOrMoreLifeOrDeath, .noPropertyPenalty, true, false⟩⟩ ∧
    evaluateArt236And236_1SexualAssault.expected
      ⟨.established, .established, 10, .negated, none, .negated, true, false, false, false, false, false, false⟩ =
      some ⟨.art236RapeOrChildRape, ⟨.threeToTenYearsFixedTerm, .noPropertyPenalty, true, true⟩⟩ ∧
    evaluateArt236And236_1SexualAssault.expected
      ⟨.established, .established, 12, .negated, none, .negated, false, true, false, false, false, false, false⟩ =
      some ⟨.art236RapeOrChildRape, ⟨.tenYearsOrMoreLifeOrDeath, .noPropertyPenalty, true, false⟩⟩ ∧
    evaluateArt236And236_1SexualAssault.expected
      ⟨.established, .established, 12, .negated, none, .negated, false, false, true, false, false, false, false⟩ =
      some ⟨.art236RapeOrChildRape, ⟨.tenYearsOrMoreLifeOrDeath, .noPropertyPenalty, true, false⟩⟩ ∧
    -- (b) 轻伤或严重性病在 13 周岁 vs 14 周岁的升档分水岭（13周岁入第3款 ≥120个月，14周岁入第1款 36..120个月从重）
    evaluateArt236And236_1SexualAssault.expected
      ⟨.established, .established, 13, .established, none, .negated, false, false, false, false, true, false, false⟩ =
      some ⟨.art236RapeOrChildRape, ⟨.tenYearsOrMoreLifeOrDeath, .noPropertyPenalty, true, false⟩⟩ ∧
    evaluateArt236And236_1SexualAssault.expected
      ⟨.established, .established, 14, .established, none, .negated, false, false, false, false, true, false, false⟩ =
      some ⟨.art236RapeOrChildRape, ⟨.threeToTenYearsFixedTerm, .noPropertyPenalty, true, false⟩⟩ ∧
    -- (c) 感染艾滋病病毒（第4条）在 14..17 周岁及成年均直接触发第236条第3款第6项重伤升档
    evaluateArt236And236_1SexualAssault.expected
      ⟨.established, .established, 15, .established, none, .negated, false, false, false, false, false, true, false⟩ =
      some ⟨.art236RapeOrChildRape, ⟨.tenYearsOrMoreLifeOrDeath, .noPropertyPenalty, false, false⟩⟩ ∧
    evaluateArt236And236_1SexualAssault.expected
      ⟨.established, .established, 19, .established, none, .negated, false, false, false, false, false, true, false⟩ =
      some ⟨.art236RapeOrChildRape, ⟨.tenYearsOrMoreLifeOrDeath, .noPropertyPenalty, false, false⟩⟩ := by
  decide

/-- 定理 12（《刑法修正案（十一）》第236条之一照护职责性侵边界与第2款强奸罪择一重竞合桥）：
对任一特殊职责身份 `role`（含《法释〔2023〕3号》第15条共同生活照顾人员）：
1. 在 `14 ≤ age < 16`（14、15周岁）且无暴力胁迫、未利用优势地位迫使时，构成负有照护职责人员性侵罪（基础 `0..36` 个月，具解释第5条恶劣情节升 `36..120` 个月）；
2. 一旦在 14、15 周岁同时采用暴力胁迫或利用优势地位/孤立无援境地迫使（《法释〔2023〕3号》第6条），依第236条之一第2款择一重转定强奸罪（起刑点由 `0` 个月跃升至 `36` 个月且必从重）；
3. 年满 16 周岁（`16..17`）无强制无压迫时不再构成第236条之一，但若利用优势地位/孤立无援迫使仍依解释第6条定强奸罪。 -/
theorem art236_1CareDutySexualAssault_age14To15_and_art236_heavierCompetition_iff
    (role : SpecialCareDutyRole) :
    -- 1. 15周岁+特殊职责+无强制压迫：基础档 0..36 个月，恶劣情节档 36..120 个月
    evaluateArt236And236_1SexualAssault.expected
      ⟨.established, .established, 15, .negated, some role, .negated, false, false, false, false, false, false, false⟩ =
      some ⟨.art236_1CareDutySexualAssault, ⟨.upToThreeYearsFixedTerm, .noPropertyPenalty, false, false⟩⟩ ∧
    evaluateArt236And236_1SexualAssault.expected
      ⟨.established, .established, 15, .negated, some role, .negated, false, false, false, true, false, false, false⟩ =
      some ⟨.art236_1CareDutySexualAssault, ⟨.threeToTenYearsFixedTerm, .noPropertyPenalty, false, false⟩⟩ ∧
    -- 2. 15周岁+特殊职责+利用优势地位迫使（解释第6条 & 第236条之一第2款）：择一重升格为第236条强奸罪（≥36个月从重）
    evaluateArt236And236_1SexualAssault.expected
      ⟨.established, .established, 15, .negated, some role, .established, true, false, false, false, false, false, false⟩ =
      some ⟨.art236RapeOrChildRape, ⟨.threeToTenYearsFixedTerm, .noPropertyPenalty, true, false⟩⟩ ∧
    -- 3. 16周岁精确出罪边界 vs 利用优势地位迫使仍定强奸罪
    evaluateArt236And236_1SexualAssault.expected
      ⟨.established, .established, 16, .negated, some role, .negated, false, false, false, true, false, false, false⟩ =
      none ∧
    evaluateArt236And236_1SexualAssault.expected
      ⟨.established, .established, 16, .negated, some role, .established, true, false, false, false, false, false, false⟩ =
      some ⟨.art236RapeOrChildRape, ⟨.threeToTenYearsFixedTerm, .noPropertyPenalty, true, false⟩⟩ := by
  cases role <;> decide

/-- 定理 13：第237条猥亵儿童升档（`0..60` vs `60..180` 个月）与《法释〔2023〕3号》第7至10条网络“隔空猥亵”、直播第365条竞合及致伤第234/232条择一重定理。 -/
theorem art237IndecencyAndChildMolestation_aggravation_and_remoteOnline_iff :
    -- 1. 13周岁儿童网络隔空猥亵（无身体接触）：直接构成猥亵儿童罪（0..60个月）；若致自残自杀或侵入/影像胁迫传播则升入 60..180 个月
    evaluateArt237MolestationAndOnline.expected
      ⟨13, .negated, .established, .negated, false, false, false, false, false, false, none⟩ =
      some ⟨.art237ChildMolestation, ⟨.upToFiveYearsFixedTerm, .noPropertyPenalty, false, false⟩⟩ ∧
    evaluateArt237MolestationAndOnline.expected
      ⟨13, .negated, .established, .negated, false, false, true, false, false, false, none⟩ =
      some ⟨.art237ChildMolestation, ⟨.fiveToFifteenYearsFixedTerm, .noPropertyPenalty, false, false⟩⟩ ∧
    evaluateArt237MolestationAndOnline.expected
      ⟨13, .established, .negated, .negated, false, false, false, true, false, false, none⟩ =
      some ⟨.art237ChildMolestation, ⟨.fiveToFifteenYearsFixedTerm, .noPropertyPenalty, false, false⟩⟩ ∧
    -- 2. 14..17周岁未成年人受网络隔空胁迫诱骗定强制猥亵罪；18周岁成年人无身体接触仅网络暴露不适用解释第9条未成年人隔空猥亵规则
    evaluateArt237MolestationAndOnline.expected
      ⟨14, .negated, .established, .negated, false, false, false, false, false, false, none⟩ =
      some ⟨.art237ForcibleIndecency, ⟨.upToFiveYearsOrDetention, .noPropertyPenalty, false, false⟩⟩ ∧
    evaluateArt237MolestationAndOnline.expected
      ⟨17, .negated, .established, .negated, true, false, false, false, false, false, none⟩ =
      some ⟨.art237ForcibleIndecency, ⟨.fiveToFifteenYearsFixedTerm, .noPropertyPenalty, false, false⟩⟩ ∧
    evaluateArt237MolestationAndOnline.expected
      ⟨18, .negated, .established, .negated, false, false, false, false, false, false, none⟩ =
      none ∧
    -- 3. 网络直播同时构成组织淫秽表演罪且更重（解释第9条第2款）及致伤亡构成故意伤害/杀人更重（解释第10条）的择一重路由
    evaluateArt237MolestationAndOnline.expected
      ⟨15, .negated, .established, .negated, false, false, false, false, true, false, none⟩ =
      some ⟨.art365OrganizingObscenePerformanceHeavier, ⟨.threeToTenYearsFixedTerm, .mandatoryFine, false, false⟩⟩ ∧
    evaluateArt237MolestationAndOnline.expected
      ⟨12, .established, .negated, .negated, false, false, true, false, false, true, some .tenYearsOrMoreLifeOrDeath⟩ =
      some ⟨.art234Or232InjuryHomicideHeavier, ⟨.tenYearsOrMoreLifeOrDeath, .noPropertyPenalty, false, false⟩⟩ := by
  decide

/-- 定理 14：《法释〔2023〕3号》第11至14条成年被告人（17 vs 18 周岁）与未成年被害人（17 vs 18 周岁）双边界、缓刑禁止、从业禁止与精神心理康复赔偿充要定理。 -/
theorem fashi2023_3_arts11To14_adultDefendantRestrictions_and_psychRehabDamages_iff
    (f : Fashi2023CollateralFacts) :
    let out := evaluateFashi2023_3CollateralRules.expected f
    (out.strictPleaLeniencyScrutiny = true ↔
      f.victimAgeYears < 18 ∧ 18 ≤ f.actorAgeYears ∧ f.pleadedGuiltyAndAcceptedPunishment = true) ∧
    (out.probationGenerallyBarred = true ↔
      f.victimAgeYears < 18 ∧ 18 ≤ f.actorAgeYears ∧ f.isRapeOffence = true) ∧
    (out.minorVenueRestrainingOrderEligible = true ↔
      f.victimAgeYears < 18 ∧ f.exceptionallyGrantedProbation = true) ∧
    (out.mandatoryOccupationalProhibition = true ↔
      f.victimAgeYears < 18 ∧ f.usedOccupationalConvenience = true) ∧
    (out.medicalAndRehabDamagesRequired = true ↔
      f.victimAgeYears < 18 ∧ f.causedPersonalHarm = true) ∧
    (out.psychRehabIncludedInReasonableCosts = true ↔
      f.victimAgeYears < 18 ∧ f.causedPersonalHarm = true ∧ f.documentedPsychTreatmentNeeded = true) := by
  dsimp only [evaluateFashi2023_3CollateralRules]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    simp [Bool.and_eq_true, decide_eq_true_eq, and_assoc]

/-! ## 五、第238条非法拘禁暴力转化、索债拘禁分流与第239条绑架罪及绑架抢劫答复双轨罪数 -/
/-- 《刑法》第238条与第239条非法剥夺人身自由及绑架案件的四类主观目的与行为形态（含索取债务扣押拘禁、勒索财物绑架、绑架作为人质、以勒索财物为目的偷盗婴幼儿）。 -/
@[legal_model, legal_non_action] inductive DetentionOrKidnappingPurpose where
  | ordinaryIllegalDetention
  | debtCollectionDetention
  | ransomExtortionKidnapping
  | hostageTakingKidnapping
  | ransomStealingInfantOrToddler
  deriving DecidableEq, Repr

@[legal_model] def detentionOrKidnappingPurposes :
    LegalModel (List DetentionOrKidnappingPurpose) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 239 "1"
        "以勒索财物为目的绑架他人的，或者绑架他人作为人质的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产；情节较轻的，处五年以上十年以下有期徒刑，并处罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 238 "1"
         "非法拘禁他人或者以其他方法非法剥夺他人人身自由的，处三年以下有期徒刑、拘役、管制或者剥夺政治权利。具有殴打、侮辱情节的，从重处罚。",
        .relatedProvision, "第238条第1款普通非法拘禁或者以其他方法非法剥夺人身自由。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 238 "3"
         "为索取债务非法扣押、拘禁他人的，依照前两款的规定处罚。",
        .relatedProvision, "第238条第3款为索取债务非法扣押、拘禁他人的，依照非法拘禁罪处罚。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 239 "3"
         "以勒索财物为目的偷盗婴幼儿的，依照前两款的规定处罚。",
        .relatedProvision, "第239条第3款以勒索财物为目的偷盗婴幼儿的，依照绑架罪前两款处罚。"⟩]
     methods := [.literal, .systematic]
     conclusion := "同为扣押他人索要款项，为索取债务的依第238条第3款定非法拘禁罪，以勒索财物为目的绑架或偷盗婴幼儿的依第239条定绑架罪。"
     scopeNote := "索取高利贷、赌债等法律不予保护的债务非法扣押、拘禁他人的，司法解释亦归入第238条第3款非法拘禁罪。" },
   [.ordinaryIllegalDetention,
    .debtCollectionDetention,
    .ransomExtortionKidnapping,
    .hostageTakingKidnapping,
    .ransomStealingInfantOrToddler]⟩

@[legal_model] def detentionOrKidnappingPurposeTerms :
    LegalModel.EnumerationMapping detentionOrKidnappingPurposes :=
  { entries := [
      ("非法拘禁他人", [.ordinaryIllegalDetention]),
      ("为索取债务", [.debtCollectionDetention]),
      ("以勒索财物为目的绑架他人的", [.ransomExtortionKidnapping]),
      ("绑架他人作为人质的", [.hostageTakingKidnapping]),
      ("偷盗婴幼儿的", [.ransomStealingInfantOrToddler])] }
/-- 最高人民法院研究室《绑架勒索过程中又有抢劫行为答复》区分的两类当场劫财对象。 -/
@[legal_model, legal_non_action] inductive KidnappingConcurrentRobberyTarget where
  | sameKidnappedVictim
  | anotherThirdPerson
  deriving DecidableEq, Repr

@[legal_model] def kidnappingConcurrentRobberyTargets :
    LegalModel (List KidnappingConcurrentRobberyTarget) :=
  ⟨{ source := ⟨⟨.pending "fayan_2001_kidnap_robbery" "最高人民法院研究室关于对在绑架勒索犯罪过程中对同一受害人又有抢劫行为应如何定罪问题的答复",
        "2001-11-18", .body, "2"⟩,
        "行为人在绑架勒索犯罪过程中，又抢劫同一被害人财物的，应以绑架勒索罪定罪，从重处罚；同时又抢劫他人财物的，应分别以绑架勒索罪、抢劫罪定罪，实行数罪并罚。"⟩
     methods := [.literal]
     conclusion := "绑架勒索犯罪过程中伴随抢劫行为的，严格按劫取对象系“同一被害人”抑或“他人财物”决定一罪从重或数罪并罚。"
     scopeNote := "若既抢劫被绑架人本人又抢劫在场其他第三人财物，因已包含抢劫他人财物，适用数罪并罚分支。" },
   [.sameKidnappedVictim,
    .anotherThirdPerson]⟩

@[legal_model] def kidnappingConcurrentRobberyTargetTerms :
    LegalModel.EnumerationMapping kidnappingConcurrentRobberyTargets :=
  { entries := [
      ("同一被害人", [.sameKidnappedVictim]),
      ("抢劫他人财物的", [.anotherThirdPerson])] }
/-- 第238条非法拘禁罪、暴力致伤残死亡转化与第239条绑架罪（含绑架抢劫答复）的五类罪名及罪数处断结论。 -/
@[legal_model, legal_non_action] inductive DetentionKidnappingDispositionRoute where
  | art238FalseImprisonment
  | art234ConvertedIntentionalInjury
  | art232ConvertedIntentionalHomicide
  | art239SingleKidnapping
  | art239AndArt263Cumulative
  deriving DecidableEq, Repr

@[legal_model] def detentionKidnappingDispositionRoutes :
    LegalModel (List DetentionKidnappingDispositionRoute) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 238 "2"
        "犯前款罪，致人重伤的，处三年以上十年以下有期徒刑；致人死亡的，处十年以上有期徒刑。使用暴力致人伤残、死亡的，依照本法第二百三十四条、第二百三十二条的规定定罪处罚。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 238 "1"
         "非法拘禁他人或者以其他方法非法剥夺他人人身自由的，处三年以下有期徒刑、拘役、管制或者剥夺政治权利。具有殴打、侮辱情节的，从重处罚。",
        .relatedProvision, "第238条第1款非法拘禁本罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 239 "1"
         "以勒索财物为目的绑架他人的，或者绑架他人作为人质的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产；情节较轻的，处五年以上十年以下有期徒刑，并处罚金。",
        .relatedProvision, "第239条第1款绑架本罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 241 "4"
         "收买被拐卖的妇女、儿童，并有第二款、第三款规定的犯罪行为的，依照数罪并罚的规定处罚。",
        .relatedProvision, "刑法分则明文“依照数罪并罚的规定处罚”之并罚处断模式。"⟩,
       ⟨⟨⟨.pending "fayan_2001_kidnap_robbery" "最高人民法院研究室关于对在绑架勒索犯罪过程中对同一受害人又有抢劫行为应如何定罪问题的答复",
         "2001-11-18", .body, "2"⟩,
         "行为人在绑架勒索犯罪过程中，又抢劫同一被害人财物的，应以绑架勒索罪定罪，从重处罚；同时又抢劫他人财物的，应分别以绑架勒索罪、抢劫罪定罪，实行数罪并罚。"⟩,
        .authoritativeInterpretation, "绑架过程中抢劫同一被害人以绑架一罪从重处罚，同时抢劫他人财物的以绑架罪与抢劫罪数罪并罚。"⟩]
     methods := [.literal, .systematic]
     conclusion := "涵盖非法拘禁本罪、非法拘禁使用暴力致伤残转第234条、使用暴力致死转第232条、绑架一罪（含劫取同一被害人从重）以及绑架罪与抢劫罪数罪并罚五类路由。"
     scopeNote := "现行刑法已将1995年请示中的“绑架勒索罪”统一吸收规定于第239条绑架罪。" },
   [.art238FalseImprisonment,
    .art234ConvertedIntentionalInjury,
    .art232ConvertedIntentionalHomicide,
    .art239SingleKidnapping,
    .art239AndArt263Cumulative]⟩

@[legal_model] def detentionKidnappingDispositionRouteTerms :
    LegalModel.EnumerationMapping detentionKidnappingDispositionRoutes :=
  { entries := [
      ("非法拘禁他人", [.art238FalseImprisonment]),
      ("第二百三十四条", [.art234ConvertedIntentionalInjury]),
      ("第二百三十二条", [.art232ConvertedIntentionalHomicide]),
      ("绑架他人的", [.art239SingleKidnapping]),
      ("数罪并罚", [.art239AndArt263Cumulative])] }
/-- 第238条非法拘禁罪（含索债拘禁、殴打侮辱、国家机关工作人员利用职权及暴力致伤残死亡转化）案件输入。 -/
@[legal_model] structure Art238FalseImprisonmentFacts where
  deprivedLibertyEstablished : FactStatus
  isDebtCollectionDetention : Bool
  hasBeatingOrInsultPlot : Bool
  stateOrganOfficialAbusingPower : Bool
  usedViolenceBeyondDetention : FactStatus
  harm : BodilyHarmSeverity
  deriving DecidableEq, Repr

/-- 第238条或第239条处断结果：罪名/罪数路由与主罪法定刑幅度。 -/
@[legal_model] structure DetentionKidnappingOutcome where
  route : DetentionKidnappingDispositionRoute
  primaryBand : PersonalRightsSentenceBand
  deriving DecidableEq, Repr

/-- 第239条绑架罪与最高法研究室绑架抢劫答复案件输入。 -/
@[legal_model] structure Art239KidnappingFacts where
  abductionOrStealingEstablished : FactStatus
  purpose : DetentionOrKidnappingPurpose
  victimAgeYears : Nat
  lighterCircumstances : Bool
  killedHostage : Bool
  intentionallyInjuredHostageSeriousOrDeath : Bool
  concurrentRobberyTarget : Option KidnappingConcurrentRobberyTarget
  deriving DecidableEq, Repr
/-- 《刑法》第238条第1至4款非法拘禁罪、结果加重与暴力转化模型：普通拘禁（含第3款索债扣押拘禁）处三年以下（殴打侮辱或第4款国家机关工作人员利用职权的从重处罚）；非超限度暴力致重伤处三至十年、致死亡处十年以上有期徒刑（`120..180` 个月）；使用暴力致人伤残、死亡的，分别转定第234条故意伤害罪、第232条故意杀人罪。 -/
@[legal_model] def evaluateArt238FalseImprisonment :
    LegalModel (Art238FalseImprisonmentFacts → Option DetentionKidnappingOutcome) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 238 "2"
        "犯前款罪，致人重伤的，处三年以上十年以下有期徒刑；致人死亡的，处十年以上有期徒刑。使用暴力致人伤残、死亡的，依照本法第二百三十四条、第二百三十二条的规定定罪处罚。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 238 "1"
         "非法拘禁他人或者以其他方法非法剥夺他人人身自由的，处三年以下有期徒刑、拘役、管制或者剥夺政治权利。具有殴打、侮辱情节的，从重处罚。",
        .relatedProvision, "非法拘禁基础档处三年以下有期徒刑、拘役、管制或剥夺政治权利，具有殴打、侮辱情节的从重处罚。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 238 "3"
         "为索取债务非法扣押、拘禁他人的，依照前两款的规定处罚。",
        .relatedProvision, "为索取债务非法扣押、拘禁他人的依照前两款处罚。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 238 "4"
         "国家机关工作人员利用职权犯前三款罪的，依照前三款的规定从重处罚。",
        .relatedProvision, "国家机关工作人员利用职权犯前三款罪的依照前三款从重处罚。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 234 "2"
         "犯前款罪，致人重伤的，处三年以上十年以下有期徒刑；致人死亡或者以特别残忍手段致人重伤造成严重残疾的，处十年以上有期徒刑、无期徒刑或者死刑。本法另有规定的，依照规定。",
        .relatedProvision, "使用暴力致人伤残转化适用第234条故意伤害罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 232 "1"
         "故意杀人的，处死刑、无期徒刑或者十年以上有期徒刑；情节较轻的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "使用暴力致人死亡转化适用第232条故意杀人罪（解锁无期徒刑与死刑）。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第238条第2款前段致死仅处十年以上有期徒刑（最高15年即180个月），一旦确证“使用暴力”致人伤残或死亡即转化为第234条或第232条（致死最高可至无期徒刑或死刑）。"
     scopeNote := "当出现重伤或死亡结果但“是否使用超出拘禁限度暴力”处于 `.undetermined` 时返回 `none`。"
     externalFacts := ["非法剥夺人身自由事实、是否系索取债务、国家机关工作人员职权利用及暴力致伤残死亡因果鉴定。"] },
   fun f =>
     match f.deprivedLibertyEstablished with
     | .established =>
       let heavier := f.hasBeatingOrInsultPlot || f.stateOrganOfficialAbusingPower
       match f.harm with
       | .noCriminalInjury | .minorInjury =>
         some ⟨.art238FalseImprisonment,
           ⟨.upToThreeYearsOrPoliticalDeprivation, .noPropertyPenalty, heavier, false⟩⟩
       | .disablingOrSeriousInjury =>
         match f.usedViolenceBeyondDetention with
         | .established =>
           some ⟨.art234ConvertedIntentionalInjury,
             ⟨.threeToTenYearsFixedTerm, .noPropertyPenalty, f.stateOrganOfficialAbusingPower, false⟩⟩
         | .negated =>
           some ⟨.art238FalseImprisonment,
             ⟨.threeToTenYearsFixedTerm, .noPropertyPenalty, heavier, false⟩⟩
         | .undetermined => none
       | .cruelMeansSevereDisability =>
         match f.usedViolenceBeyondDetention with
         | .established =>
           some ⟨.art234ConvertedIntentionalInjury,
             ⟨.tenYearsOrMoreLifeOrDeath, .noPropertyPenalty, f.stateOrganOfficialAbusingPower, false⟩⟩
         | .negated =>
           some ⟨.art238FalseImprisonment,
             ⟨.threeToTenYearsFixedTerm, .noPropertyPenalty, heavier, false⟩⟩
         | .undetermined => none
       | .victimDeath =>
         match f.usedViolenceBeyondDetention with
         | .established =>
           some ⟨.art232ConvertedIntentionalHomicide,
             ⟨.tenYearsOrMoreLifeOrDeath, .noPropertyPenalty, f.stateOrganOfficialAbusingPower, false⟩⟩
         | .negated =>
           some ⟨.art238FalseImprisonment,
             ⟨.tenToFifteenYearsFixedTerm, .noPropertyPenalty, heavier, false⟩⟩
         | .undetermined => none
     | _ => none⟩
/-- 《刑法》第239条第1至3款联读最高法研究室《绑架勒索过程中又有抢劫行为答复》定罪量刑模型：区分索债拘禁（分流第238条）与勒索/人质/偷盗婴幼儿（`< 6` 周岁）绑架；刻画较轻档（`60..120` 个月+罚金）、基本档（`≥ 120` 个月/无期+罚金或没收财产）、杀害或故意伤害被绑架人致重伤死亡绝对重刑档（无期或死刑+没收财产），以及抢劫同一被害人一罪从重 vs 抢劫他人财物数罪并罚。 -/
@[legal_model] def evaluateArt239KidnappingAndRobbery :
    LegalModel (Art239KidnappingFacts → Option DetentionKidnappingOutcome) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 239 "2"
        "犯前款罪，杀害被绑架人的，或者故意伤害被绑架人，致人重伤、死亡的，处无期徒刑或者死刑，并处没收财产。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 239 "1"
         "以勒索财物为目的绑架他人的，或者绑架他人作为人质的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产；情节较轻的，处五年以上十年以下有期徒刑，并处罚金。",
        .relatedProvision, "绑架基本档处十年以上有期徒刑或无期徒刑并处罚金或没收财产；情节较轻处五至十年有期徒刑并处罚金。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 239 "3"
         "以勒索财物为目的偷盗婴幼儿的，依照前两款的规定处罚。",
        .relatedProvision, "以勒索财物为目的偷盗婴幼儿的依照绑架罪前两款处罚。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 238 "3"
         "为索取债务非法扣押、拘禁他人的，依照前两款的规定处罚。",
        .relatedProvision, "为索取债务非法扣押、拘禁他人的不构成绑架罪，依第238条第3款定非法拘禁罪。"⟩,
       ⟨⟨⟨.pending "fashi_2016_28" "最高人民法院关于审理拐卖妇女儿童犯罪案件具体应用法律若干问题的解释",
         "2017-01-01", 9, "1"⟩,
         "刑法第二百四十条、第二百四十一条规定的儿童，是指不满十四周岁的人。其中，不满一周岁的为婴儿，一周岁以上不满六周岁的为幼儿。"⟩,
        .authoritativeInterpretation, "不满一周岁为婴儿、一周岁以上不满六周岁为幼儿，故“婴幼儿”严格对应 `< 6` 周岁。"⟩,
       ⟨⟨⟨.pending "fayan_2001_kidnap_robbery" "最高人民法院研究室关于对在绑架勒索犯罪过程中对同一受害人又有抢劫行为应如何定罪问题的答复",
         "2001-11-18", .body, "2"⟩,
         "行为人在绑架勒索犯罪过程中，又抢劫同一被害人财物的，应以绑架勒索罪定罪，从重处罚；同时又抢劫他人财物的，应分别以绑架勒索罪、抢劫罪定罪，实行数罪并罚。"⟩,
        .authoritativeInterpretation, "在绑架过程中又抢劫同一被害人财物的以绑架一罪定罪从重处罚；同时抢劫他人财物的以绑架罪、抢劫罪数罪并罚。"⟩]
     methods := [.literal, .systematic]
     conclusion := "杀害被绑架人或故意伤害被绑架人致重伤、死亡的，无条件适用无期徒刑或者死刑并处没收财产（排除第1款“情节较轻”降档）；伴随劫取同一被害人财物的不另定抢劫罪而从重处罚，伴随劫取第三人财物的必与抢劫罪数罪并罚。"
     scopeNote := "若 `purpose` 为普通拘禁或索取债务拘禁，本模型按第238条第3款分流返回第238条基础路由而非绑架罪。"
     externalFacts := ["绑架勒索或人质目的、被偷盗婴幼儿年龄、是否杀害或故意重伤人质、当场劫取财物归属对象。"] },
   fun f =>
     match f.abductionOrStealingEstablished with
     | .established =>
       let qualifiesArt239 :=
         match f.purpose with
         | .ransomExtortionKidnapping | .hostageTakingKidnapping => true
         | .ransomStealingInfantOrToddler => decide (f.victimAgeYears < 6)
         | .ordinaryIllegalDetention | .debtCollectionDetention => false
       if qualifiesArt239 then
         let band : PersonalRightsSentenceBand :=
           if f.killedHostage || f.intentionallyInjuredHostageSeriousOrDeath then
             ⟨.lifeOrDeathOnly, .mandatoryConfiscation,
              decide (f.concurrentRobberyTarget == some .sameKidnappedVictim), false⟩
           else if f.lighterCircumstances then
             ⟨.fiveToTenYearsFixedTerm, .mandatoryFine,
              decide (f.concurrentRobberyTarget == some .sameKidnappedVictim), false⟩
           else
             ⟨.tenYearsOrMoreOrLife, .mandatoryFineOrConfiscation,
              decide (f.concurrentRobberyTarget == some .sameKidnappedVictim), false⟩
         let route : DetentionKidnappingDispositionRoute :=
           match f.concurrentRobberyTarget with
           | some .anotherThirdPerson => .art239AndArt263Cumulative
           | _ => .art239SingleKidnapping
         some ⟨route, band⟩
       else
         match f.purpose with
         | .ordinaryIllegalDetention | .debtCollectionDetention =>
           some ⟨.art238FalseImprisonment,
             ⟨.upToThreeYearsOrPoliticalDeprivation, .noPropertyPenalty, false, false⟩⟩
         | _ => none
     | _ => none⟩
/-- 定理 15：第238条非法拘禁罪三阶结果与“使用暴力致人伤残、死亡”转化定理——特别证成非暴力转化致死封顶于 `120..180` 个月有期徒刑（无无期/死刑），而使用暴力致死转化为第232条故意杀人罪后直接解锁无期徒刑与死刑。 -/
theorem art238FalseImprisonment_ladder_violentConversion_and_officialAbuse_iff :
    -- 1. 基础档（0..36个月）及殴打侮辱/国家机关工作人员利用职权从重处罚
    evaluateArt238FalseImprisonment.expected
      ⟨.established, false, false, false, .negated, .minorInjury⟩ =
      some ⟨.art238FalseImprisonment,
        ⟨.upToThreeYearsOrPoliticalDeprivation, .noPropertyPenalty, false, false⟩⟩ ∧
    evaluateArt238FalseImprisonment.expected
      ⟨.established, false, true, false, .negated, .noCriminalInjury⟩ =
      some ⟨.art238FalseImprisonment,
        ⟨.upToThreeYearsOrPoliticalDeprivation, .noPropertyPenalty, true, false⟩⟩ ∧
    evaluateArt238FalseImprisonment.expected
      ⟨.established, false, false, true, .negated, .noCriminalInjury⟩ =
      some ⟨.art238FalseImprisonment,
        ⟨.upToThreeYearsOrPoliticalDeprivation, .noPropertyPenalty, true, false⟩⟩ ∧
    -- 2. 致人重伤：未使用超限暴力留第238条第2款（36..120个月），使用暴力转化为第234条故意伤害罪
    evaluateArt238FalseImprisonment.expected
      ⟨.established, false, false, false, .negated, .disablingOrSeriousInjury⟩ =
      some ⟨.art238FalseImprisonment,
        ⟨.threeToTenYearsFixedTerm, .noPropertyPenalty, false, false⟩⟩ ∧
    evaluateArt238FalseImprisonment.expected
      ⟨.established, false, false, false, .established, .disablingOrSeriousInjury⟩ =
      some ⟨.art234ConvertedIntentionalInjury,
        ⟨.threeToTenYearsFixedTerm, .noPropertyPenalty, false, false⟩⟩ ∧
    -- 3. 致人死亡核心断层：非暴力转化留第238条（120..180个月，不允许无期/死刑），使用暴力转第232条（解锁无期/死刑）
    evaluateArt238FalseImprisonment.expected
      ⟨.established, false, false, false, .negated, .victimDeath⟩ =
      some ⟨.art238FalseImprisonment,
        ⟨.tenToFifteenYearsFixedTerm, .noPropertyPenalty, false, false⟩⟩ ∧
    personalRightsLifeDeathEligibility.expected .tenToFifteenYearsFixedTerm = (false, false) ∧
    evaluateArt238FalseImprisonment.expected
      ⟨.established, false, false, false, .established, .victimDeath⟩ =
      some ⟨.art232ConvertedIntentionalHomicide,
        ⟨.tenYearsOrMoreLifeOrDeath, .noPropertyPenalty, false, false⟩⟩ ∧
    personalRightsLifeDeathEligibility.expected .tenYearsOrMoreLifeOrDeath = (true, true) := by
  decide

/-- 定理 16（第238条第3款索债拘禁 vs 第239条勒索绑架结构性分流）：同为扣押他人索要款项，为索取债务的归入第238条非法拘禁罪（`0..36` 个月、无财产刑），以勒索财物为目的的归入第239条绑架罪（基本档 `≥ 120` 个月/无期+必并罚金或没收财产，两基础自由刑区间 `[0, 36]` 与 `[120, ∞)` 完全不相交）。 -/
theorem debtCollectionDetention_art238_vs_ransomKidnapping_art239_asymmetry
    (m : Nat) :
    evaluateArt239KidnappingAndRobbery.expected
      ⟨.established, .debtCollectionDetention, 30, false, false, false, none⟩ =
      some ⟨.art238FalseImprisonment,
        ⟨.upToThreeYearsOrPoliticalDeprivation, .noPropertyPenalty, false, false⟩⟩ ∧
    evaluateArt239KidnappingAndRobbery.expected
      ⟨.established, .ransomExtortionKidnapping, 30, false, false, false, none⟩ =
      some ⟨.art239SingleKidnapping,
        ⟨.tenYearsOrMoreOrLife, .mandatoryFineOrConfiscation, false, false⟩⟩ ∧
    ¬(personalRightsMonthsWithinTier.expected .upToThreeYearsOrPoliticalDeprivation m = true ∧
      personalRightsMonthsWithinTier.expected .tenYearsOrMoreOrLife m = true) := by
  refine ⟨by decide, by decide, ?_⟩
  dsimp only [personalRightsMonthsWithinTier, personalRightsFixedTermBounds]
  simp only [decide_eq_true_eq]
  omega

/-- 定理 17：第239条第2、3款绑架杀害或故意重伤被绑架人绝对无期/死刑（排除任何有期徒刑整月数及排除“情节较轻”降档）与勒索偷盗婴幼儿（5周岁 vs 6周岁）边界。 -/
theorem art239Kidnapping_hostageDeathOrIntentionalSeriousInjury_mandatoryLifeOrDeath_iff
    (lighter : Bool) (m : Nat) :
    evaluateArt239KidnappingAndRobbery.expected
      ⟨.established, .hostageTakingKidnapping, 25, lighter, true, false, none⟩ =
      some ⟨.art239SingleKidnapping,
        ⟨.lifeOrDeathOnly, .mandatoryConfiscation, false, false⟩⟩ ∧
    evaluateArt239KidnappingAndRobbery.expected
      ⟨.established, .ransomExtortionKidnapping, 25, lighter, false, true, none⟩ =
      some ⟨.art239SingleKidnapping,
        ⟨.lifeOrDeathOnly, .mandatoryConfiscation, false, false⟩⟩ ∧
    personalRightsMonthsWithinTier.expected .lifeOrDeathOnly m = false ∧
    evaluateArt239KidnappingAndRobbery.expected
      ⟨.established, .ransomStealingInfantOrToddler, 5, true, false, false, none⟩ =
      some ⟨.art239SingleKidnapping,
        ⟨.fiveToTenYearsFixedTerm, .mandatoryFine, false, false⟩⟩ ∧
    evaluateArt239KidnappingAndRobbery.expected
      ⟨.established, .ransomStealingInfantOrToddler, 6, true, false, false, none⟩ =
      none := by
  refine ⟨by cases lighter <;> rfl, by cases lighter <;> rfl, rfl, rfl, rfl⟩

/-- 定理 18（最高法研究室《绑架勒索过程中又有抢劫行为答复》双轨罪数定理）：在任意绑架案件中，当场又抢劫**同一被害人**财物的，定绑架罪一罪且必从重处罚（`mandatoryHeavierWithinTier = true`）；同时又抢劫**他人**财物的，必以绑架罪与抢劫罪实行数罪并罚（`.art239AndArt263Cumulative`）。 -/
theorem kidnappingConcurrentRobbery_sameVictim_singleHeavier_vs_otherVictim_cumulative_iff
    (lighter killed injured : Bool) :
    let sameVictimOut := evaluateArt239KidnappingAndRobbery.expected
      ⟨.established, .ransomExtortionKidnapping, 28, lighter, killed, injured, some .sameKidnappedVictim⟩
    let otherVictimOut := evaluateArt239KidnappingAndRobbery.expected
      ⟨.established, .ransomExtortionKidnapping, 28, lighter, killed, injured, some .anotherThirdPerson⟩
    (∃ b, sameVictimOut = some ⟨.art239SingleKidnapping, b⟩ ∧ b.mandatoryHeavierWithinTier = true) ∧
    (∃ b, otherVictimOut = some ⟨.art239AndArt263Cumulative, b⟩ ∧ b.mandatoryHeavierWithinTier = false) := by
  cases lighter <;> cases killed <;> cases injured <;>
    exact ⟨⟨_, rfl, rfl⟩, ⟨_, rfl, rfl⟩⟩

/-! ## 六、第240至242条与《法释〔2016〕28号》第1至10条：拐卖三档阶梯、欺骗利诱婴幼儿拟制与《刑法修正案（九）》收买一律入罪改革 -/
/-- 《法释〔2016〕28号》第10条时间效力门禁：自2017年1月1日（`20170101`）起施行。 -/
@[legal_model] def fashi2016_28TemporallyApplicable :
    LegalModel (Nat → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_28" "最高人民法院关于审理拐卖妇女儿童犯罪案件具体应用法律若干问题的解释",
        "2017-01-01", 10, "1"⟩,
        "本解释自2017年1月1日起施行。"⟩
     methods := [.literal]
     conclusion := "行为或审理适用时点在 `20170101`（含当日）之后的，适用《法释〔2016〕28号》。"
     scopeNote := "以 `YYYYMMDD` 八位整数表征公历日期。" },
   fun dateYYYYMMDD => decide (20170101 ≤ dateYYYYMMDD)⟩
/-- 《法释〔2016〕28号》第9条界定的第240条、第241条儿童（`< 14`）内部三段年龄阶梯：婴儿（`< 1`）、幼儿（`1 ≤ age < 6`）与六周岁以上不满十四周岁儿童（`6 ≤ age < 14`）。 -/
@[legal_model, legal_non_action] inductive TraffickingChildAgeStage where
  | infantUnderOneYear
  | toddlerOneToUnderSixYears
  | childSixToUnderFourteenYears
  deriving DecidableEq, Repr

@[legal_model] def traffickingChildAgeStages :
    LegalModel (List TraffickingChildAgeStage) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_28" "最高人民法院关于审理拐卖妇女儿童犯罪案件具体应用法律若干问题的解释",
        "2017-01-01", 9, "1"⟩,
        "刑法第二百四十条、第二百四十一条规定的儿童，是指不满十四周岁的人。其中，不满一周岁的为婴儿，一周岁以上不满六周岁的为幼儿。"⟩
     methods := [.literal]
     conclusion := "不满十四周岁为儿童；其中不满一周岁为婴儿、一周岁以上不满六周岁为幼儿（合称“婴幼儿”，即 `< 6` 周岁）。"
     scopeNote := "已满十四周岁的人不属于第240、241条中的“儿童”（若系女性则属“妇女”）。" },
   [.infantUnderOneYear,
    .toddlerOneToUnderSixYears,
    .childSixToUnderFourteenYears]⟩

@[legal_model] def traffickingChildAgeStageTerms :
    LegalModel.EnumerationMapping traffickingChildAgeStages :=
  { entries := [
      ("不满一周岁的为婴儿", [.infantUnderOneYear]),
      ("不满六周岁的为幼儿", [.toddlerOneToUnderSixYears]),
      ("不满十四周岁的人", [.childSixToUnderFourteenYears])] }
/-- 依《法释〔2016〕28号》第9条判定被害人是否属于儿童及具体年龄分期（`< 1` 婴儿、`1..5` 幼儿、`6..13` 其他儿童、`≥ 14` 返回 `none`）。 -/
@[legal_model] def classifyTraffickingChildAgeStage :
    LegalModel (Nat → Option TraffickingChildAgeStage) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_28" "最高人民法院关于审理拐卖妇女儿童犯罪案件具体应用法律若干问题的解释",
        "2017-01-01", 9, "1"⟩,
        "刑法第二百四十条、第二百四十一条规定的儿童，是指不满十四周岁的人。其中，不满一周岁的为婴儿，一周岁以上不满六周岁的为幼儿。"⟩
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "1.6"
         "（六）以出卖为目的，偷盗婴幼儿的；",
        .relatedProvision, "第240条第1款第6项“偷盗婴幼儿”仅适用于婴儿与幼儿（即 `< 6` 周岁）。"⟩]
     methods := [.literal, .systematic]
     conclusion := "周岁 `< 1` 为婴儿、`1 ≤ age < 6` 为幼儿、`6 ≤ age < 14` 为已满六周岁儿童、`≥ 14` 不属于儿童。"
     scopeNote := "“一周岁以上”依刑法第99条包含本数 1 周岁，“不满六周岁”不包含 6 周岁。" },
   fun age =>
     if age < 1 then some .infantUnderOneYear
     else if age < 6 then some .toddlerOneToUnderSixYears
     else if age < 14 then some .childSixToUnderFourteenYears
     else none⟩
/-- 《刑法》第240条第2款明文规定的拐卖妇女、儿童六类实行环节行为。 -/
@[legal_model, legal_non_action] inductive Art240TraffickingAct where
  | abductByDeception
  | kidnapForSale
  | buyForResale
  | peddleSell
  | pickUpEscort
  | transferRelay
  deriving DecidableEq, Repr

@[legal_model] def art240TraffickingActs :
    LegalModel (List Art240TraffickingAct) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "2"
        "拐卖妇女、儿童是指以出卖为目的，有拐骗、绑架、收买、贩卖、接送、中转妇女、儿童的行为之一的。"
     methods := [.literal]
     conclusion := "以出卖为目的，实施拐骗、绑架、收买、贩卖、接送、中转妇女或儿童六类行为之一的，即构成拐卖妇女、儿童罪。"
     scopeNote := "单一环节既遂即构成犯罪，无需行为人亲自完成从拐骗到卖出全部链条。" },
   [.abductByDeception,
    .kidnapForSale,
    .buyForResale,
    .peddleSell,
    .pickUpEscort,
    .transferRelay]⟩

@[legal_model] def art240TraffickingActTerms :
    LegalModel.EnumerationMapping art240TraffickingActs :=
  { entries := [
      ("拐骗", [.abductByDeception]),
      ("绑架", [.kidnapForSale]),
      ("收买", [.buyForResale]),
      ("贩卖", [.peddleSell]),
      ("接送", [.pickUpEscort]),
      ("中转", [.transferRelay])] }
/-- 《刑法》第240条第1款第（一）至（八）项处十年以上有期徒刑或者无期徒刑（情节特别严重处死刑）的八项法定加重情形。 -/
@[legal_model, legal_non_action] inductive Art240AggravationProng where
  | item1_groupRingleader
  | item2_threeOrMoreVictims
  | item3_rapingTraffickedWoman
  | item4_luringOrForcingProstitution
  | item5_violentCoerciveAnestheticKidnap
  | item6_stealingInfantOrToddler
  | item7_seriousInjuryDeathOrSevere
  | item8_sellingAbroad
  deriving DecidableEq, Repr

@[legal_model] def art240AggravationProngs :
    LegalModel (List Art240AggravationProng) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "1"
        "拐卖妇女、儿童的，处五年以上十年以下有期徒刑，并处罚金；有下列情形之一的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产；情节特别严重的，处死刑，并处没收财产："
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "1.1"
         "（一）拐卖妇女、儿童集团的首要分子；",
        .relatedProvision, "第1项拐卖妇女、儿童集团的首要分子。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "1.2"
         "（二）拐卖妇女、儿童三人以上的；",
        .relatedProvision, "第2项拐卖妇女、儿童三人以上。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "1.3"
         "（三）奸淫被拐卖的妇女的；",
        .relatedProvision, "第3项奸淫被拐卖的妇女。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "1.4"
         "（四）诱骗、强迫被拐卖的妇女卖淫或者将被拐卖的妇女卖给他人迫使其卖淫的；",
        .relatedProvision, "第4项诱骗、强迫被拐卖的妇女卖淫或者卖给他人迫使其卖淫。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "1.5"
         "（五）以出卖为目的，使用暴力、胁迫或者麻醉方法绑架妇女、儿童的；",
        .relatedProvision, "第5项以出卖为目的，使用暴力、胁迫或者麻醉方法绑架妇女、儿童。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "1.6"
         "（六）以出卖为目的，偷盗婴幼儿的；",
        .relatedProvision, "第6项以出卖为目的，偷盗婴幼儿。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "1.7"
         "（七）造成被拐卖的妇女、儿童或者其亲属重伤、死亡或者其他严重后果的；",
        .relatedProvision, "第7项造成被拐卖的妇女、儿童或者其亲属重伤、死亡或者其他严重后果。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "1.8"
         "（八）将妇女、儿童卖往境外的。",
        .relatedProvision, "第8项将妇女、儿童卖往境外。"⟩]
     methods := [.literal]
     conclusion := "具备八项加重情形之一的由 `60..120` 个月升入 `≥ 120` 个月或无期徒刑（并处罚金或没收财产）；情节特别严重的处死刑并处没收财产。"
     scopeNote := "注意第3项拐卖人奸淫被拐卖妇女作为本罪法定升档情节一罪处断，与第241条第2、4款收买人强奸数罪并罚形成鲜明对照。" },
   [.item1_groupRingleader,
    .item2_threeOrMoreVictims,
    .item3_rapingTraffickedWoman,
    .item4_luringOrForcingProstitution,
    .item5_violentCoerciveAnestheticKidnap,
    .item6_stealingInfantOrToddler,
    .item7_seriousInjuryDeathOrSevere,
    .item8_sellingAbroad]⟩

@[legal_model] def art240AggravationProngTerms :
    LegalModel.EnumerationMapping art240AggravationProngs :=
  { entries := [
      ("集团的首要分子", [.item1_groupRingleader]),
      ("三人以上的", [.item2_threeOrMoreVictims]),
      ("奸淫被拐卖的妇女的", [.item3_rapingTraffickedWoman]),
      ("迫使其卖淫的", [.item4_luringOrForcingProstitution]),
      ("暴力、胁迫或者麻醉方法", [.item5_violentCoerciveAnestheticKidnap]),
      ("偷盗婴幼儿的", [.item6_stealingInfantOrToddler]),
      ("重伤、死亡或者其他严重后果", [.item7_seriousInjuryDeathOrSevere]),
      ("卖往境外的", [.item8_sellingAbroad])] }
/-- 《刑法》第241条第6款（《刑法修正案（九）》废除免责条款后）收买被拐卖妇女、儿童的三档从宽上限配置。 -/
@[legal_model, legal_non_action] inductive Art241BuyerLeniencyCap where
  | noStatutoryArt241Para6Leniency
  | discretionaryLighterOnlyForChild
  | discretionaryLighterOrMitigatedForWoman
  deriving DecidableEq, Repr

@[legal_model] def art241BuyerLeniencyCaps :
    LegalModel (List Art241BuyerLeniencyCap) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 241 "6"
        "收买被拐卖的妇女、儿童，对被买儿童没有虐待行为，不阻碍对其进行解救的，可以从轻处罚；按照被买妇女的意愿，不阻碍其返回原居住地的，可以从轻或者减轻处罚。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 241 "1"
         "收买被拐卖的妇女、儿童的，处三年以下有期徒刑、拘役或者管制。",
        .relatedProvision, "第241条第1款收买被拐卖的妇女、儿童一律入罪，处三年以下有期徒刑、拘役或者管制。"⟩]
     methods := [.literal, .systematic]
     conclusion := "《刑法修正案（九）》彻底废除原“可以不追究刑事责任”条款：收买儿童无虐待且不阻碍解救的仅“可以从轻处罚”（不含减轻与免责）；收买妇女按其意愿不阻碍返回原居住地的“可以从轻或者减轻处罚”（仍不含免责）。"
     scopeNote := "任何情形下均不得依第241条第6款免除刑事责任。" },
   [.noStatutoryArt241Para6Leniency,
    .discretionaryLighterOnlyForChild,
    .discretionaryLighterOrMitigatedForWoman]⟩

@[legal_model] def art241BuyerLeniencyCapTerms :
    LegalModel.EnumerationMapping art241BuyerLeniencyCaps :=
  { entries := [
      ("处三年以下有期徒刑", [.noStatutoryArt241Para6Leniency]),
      ("可以从轻处罚；", [.discretionaryLighterOnlyForChild]),
      ("可以从轻或者减轻处罚", [.discretionaryLighterOrMitigatedForWoman])] }
/-- 第240至242条及《法释〔2016〕28号》第1至8条涉拐卖、骗婚诈骗、收买并罚及阻碍解救的六类罪名与罪数处断路由。 -/
@[legal_model, legal_non_action] inductive TraffickingBuyerObstructionRoute where
  | art240TraffickingWomenOrChildren
  | art266MarriageCollusionFraud
  | art241SingleBuyingConviction
  | art241CumulativePunishmentWithOtherCrimes
  | art242Para2MobObstructionRingleader
  | art277ViolentOrThreatObstruction
  deriving DecidableEq, Repr

@[legal_model] def traffickingBuyerObstructionRoutes :
    LegalModel (List TraffickingBuyerObstructionRoute) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_28" "最高人民法院关于审理拐卖妇女儿童犯罪案件具体应用法律若干问题的解释",
        "2017-01-01", 7, "1"⟩,
        "收买被拐卖的妇女、儿童，又以暴力、威胁方法阻碍国家机关工作人员解救被收买的妇女、儿童，或者聚众阻碍国家机关工作人员解救被收买的妇女、儿童，构成妨害公务罪、聚众阻碍解救被收买的妇女、儿童罪的，依照数罪并罚的规定处罚。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2016_28" "最高人民法院关于审理拐卖妇女儿童犯罪案件具体应用法律若干问题的解释",
         "2017-01-01", 2, "1"⟩,
         "医疗机构、社会福利机构等单位的工作人员以非法获利为目的，将所诊疗、护理、抚养的儿童出卖给他人的，以拐卖儿童罪论处。"⟩,
        .authoritativeInterpretation, "医疗机构、社会福利机构工作人员以非法获利为目的出卖所诊疗护理抚养儿童的以拐卖儿童罪论处。"⟩,
       ⟨⟨⟨.pending "fashi_2016_28" "最高人民法院关于审理拐卖妇女儿童犯罪案件具体应用法律若干问题的解释",
         "2017-01-01", 3, "2"⟩,
         "以介绍婚姻为名，与被介绍妇女串通骗取他人钱财，数额较大的，应当以诈骗罪追究刑事责任。"⟩,
        .authoritativeInterpretation, "以介绍婚姻为名与被介绍妇女串通骗取他人钱财数额较大的以诈骗罪追究刑事责任。"⟩,
       ⟨⟨⟨.pending "fashi_2016_28" "最高人民法院关于审理拐卖妇女儿童犯罪案件具体应用法律若干问题的解释",
         "2017-01-01", 5, "1"⟩,
         "收买被拐卖的妇女，业已形成稳定的婚姻家庭关系，解救时被买妇女自愿继续留在当地共同生活的，可以视为“按照被买妇女的意愿，不阻碍其返回原居住地”。"⟩,
        .authoritativeInterpretation, "收买被拐卖的妇女单罪定性。"⟩,
       ⟨⟨⟨.pending "fashi_2016_28" "最高人民法院关于审理拐卖妇女儿童犯罪案件具体应用法律若干问题的解释",
         "2017-01-01", 6, "1"⟩,
         "收买被拐卖的妇女、儿童后又组织、强迫卖淫或者组织乞讨、进行违反治安管理活动等构成其他犯罪的，依照数罪并罚的规定处罚。"⟩,
        .authoritativeInterpretation, "收买后又组织强迫卖淫或组织乞讨等构成其他犯罪的数罪并罚。"⟩]
     methods := [.literal, .systematic]
     conclusion := "完整区分拐卖罪、串通骗婚诈骗罪、单纯收买罪、收买并犯他罪数罪并罚、聚众阻碍解救首要分子罪及妨害公务罪六条法条路由。"
     scopeNote := "收买人又出卖的依第241条第5款直接转化为第240条拐卖妇女、儿童罪。" },
   [.art240TraffickingWomenOrChildren,
    .art266MarriageCollusionFraud,
    .art241SingleBuyingConviction,
    .art241CumulativePunishmentWithOtherCrimes,
    .art242Para2MobObstructionRingleader,
    .art277ViolentOrThreatObstruction]⟩

@[legal_model] def traffickingBuyerObstructionRouteTerms :
    LegalModel.EnumerationMapping traffickingBuyerObstructionRoutes :=
  { entries := [
      ("拐卖儿童罪", [.art240TraffickingWomenOrChildren]),
      ("诈骗罪", [.art266MarriageCollusionFraud]),
      ("收买被拐卖的妇女", [.art241SingleBuyingConviction]),
      ("依照数罪并罚的规定处罚", [.art241CumulativePunishmentWithOtherCrimes]),
      ("聚众阻碍解救被收买的妇女", [.art242Para2MobObstructionRingleader]),
      ("妨害公务罪", [.art277ViolentOrThreatObstruction])] }
/-- 《法释〔2016〕28号》第2、3条医疗/福利机构人员出卖儿童与借介绍婚姻出卖 vs 串通骗婚诈骗分流事实。 -/
@[legal_model] structure Fashi2016SpecialSaleFacts where
  isMedicalOrWelfareStaffSellingCaredChild : Bool
  forIllegalProfitPurpose : FactStatus
  underGuiseOfMarriageIntroduction : Bool
  withheldIdRestrictedLibertyOrExploitedHelplessnessAgainstWill : FactStatus
  colludedWithWomanToDefraudLargeAmount : FactStatus
  deriving DecidableEq, Repr

/-- 第240条拐卖妇女、儿童罪及《法释〔2016〕28号》第1、9条三档量刑输入。 -/
@[legal_model] structure Art240TraffickingFacts where
  purposeToSellEstablished : FactStatus
  traffickingAct : Option Art240TraffickingAct
  victimCount : Nat
  youngestVictimAgeYears : Nat
  secretlyStoleVictim : Bool
  deceivedOrLuredAwayFromGuardian : Bool
  isGroupRingleader : Bool
  rapedTraffickedWoman : Bool
  luredOrForcedProstitution : Bool
  violentCoerciveOrAnestheticKidnap : Bool
  causedSeriousInjuryDeathOrSevere : Bool
  soldAbroad : Bool
  especiallySeriousPlot : Bool
  deriving DecidableEq, Repr

/-- 第241条收买被拐卖的妇女、儿童罪（《刑法修正案（九）》及《法释〔2016〕28号》第4至8条）事实输入。 -/
@[legal_model] structure Art241BuyerFacts where
  buyingEstablished : FactStatus
  multiFamilyInvolvement : Bool
  playedPrincipalRoleInFamilyBuying : Bool
  resoldBoughtVictim : Bool
  resaleBandIfConverted : Option PersonalRightsSentenceBand
  victimIsChildUnder14 : Bool
  maltreatedBoughtChild : FactStatus
  hidOrTransferredChildRefusingPersuasionDuringRescue : Bool
  otherwiseObstructedChildRescue : Bool
  obstructedWomanReturnAgainstWill : Bool
  formedStableMarriageAndWomanVoluntarilyStaysAtRescue : Bool
  forciblyHadSexWithBoughtWoman : Bool
  illegallyDeprivedLibertyInjuredOrInsulted : Bool
  organizedProstitutionOrBeggingCrime : Bool
  violentlyOrMobObstructedOfficialRescueCrime : Bool
  deriving DecidableEq, Repr

/-- 第241条收买行为法律评价输出：罪名路由、主罪法定刑、是否构成刑事犯罪、是否绝对排除免除刑责、以及第241条第6款从宽上限。 -/
@[legal_model] structure Art241BuyerEvaluation where
  route : TraffickingBuyerObstructionRoute
  primaryBand : PersonalRightsSentenceBand
  isCriminalConviction : Bool
  completeExemptionAllowed : Bool
  leniencyCap : Art241BuyerLeniencyCap
  deriving DecidableEq, Repr

/-- 第242条阻碍解救被收买的妇女、儿童行为三向分流事实输入。 -/
@[legal_model] structure Art242ObstructionFacts where
  obstructingStateOrganRescueEstablished : FactStatus
  isMobObstructionRingleader : Bool
  usedViolenceOrThreat : Bool
  deriving DecidableEq, Repr
/-- 《法释〔2016〕28号》第2条与第3条特殊出卖及婚姻介绍分流模型：医疗、社会福利机构工作人员以非法获利为目的出卖所诊疗、护理、抚养儿童的定拐卖儿童罪；以介绍婚姻为名扣押证件、限制自由或利用人地生疏孤立无援违背妇女意志出卖的定拐卖妇女罪；与被介绍妇女串通骗取钱财数额较大的定诈骗罪。 -/
@[legal_model] def evaluateFashi2016_28SpecialSaleRouting :
    LegalModel (Fashi2016SpecialSaleFacts → Option TraffickingBuyerObstructionRoute) :=
  ⟨{ source := ⟨⟨.pending "fashi_2016_28" "最高人民法院关于审理拐卖妇女儿童犯罪案件具体应用法律若干问题的解释",
        "2017-01-01", 3, "1"⟩,
        "以介绍婚姻为名，采取非法扣押身份证件、限制人身自由等方式，或者利用妇女人地生疏、语言不通、孤立无援等境况，违背妇女意志，将其出卖给他人的，应当以拐卖妇女罪追究刑事责任。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2016_28" "最高人民法院关于审理拐卖妇女儿童犯罪案件具体应用法律若干问题的解释",
         "2017-01-01", 2, "1"⟩,
         "医疗机构、社会福利机构等单位的工作人员以非法获利为目的，将所诊疗、护理、抚养的儿童出卖给他人的，以拐卖儿童罪论处。"⟩,
        .authoritativeInterpretation, "医疗机构、社会福利机构工作人员以非法获利为目的出卖所诊疗护理抚养儿童的以拐卖儿童罪论处。"⟩,
       ⟨⟨⟨.pending "fashi_2016_28" "最高人民法院关于审理拐卖妇女儿童犯罪案件具体应用法律若干问题的解释",
         "2017-01-01", 3, "2"⟩,
         "以介绍婚姻为名，与被介绍妇女串通骗取他人钱财，数额较大的，应当以诈骗罪追究刑事责任。"⟩,
        .authoritativeInterpretation, "以介绍婚姻为名与被介绍妇女串通骗取他人钱财数额较大的以诈骗罪追究刑事责任。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "2"
         "拐卖妇女、儿童是指以出卖为目的，有拐骗、绑架、收买、贩卖、接送、中转妇女、儿童的行为之一的。",
        .relatedProvision, "刑法第240条第2款拐卖妇女、儿童罪以出卖为目的违背被害人意志或侵害监护权。"⟩]
     methods := [.literal, .systematic]
     conclusion := "是否违背被介绍妇女意志系拐卖妇女罪与串通骗婚诈骗罪的根本分界：违背意志出卖人身的入第240条，串通骗财的入第266条诈骗罪。"
     scopeNote := "医疗或福利机构人员非以非法获利为目的的民间送养行为不适用解释第2条（另核遗弃罪等规定）。"
     externalFacts := ["单位职责身份、非法获利目的、是否违背妇女意志或与妇女串通骗取彩礼钱财数额。"] },
   fun f =>
     if f.isMedicalOrWelfareStaffSellingCaredChild then
       match f.forIllegalProfitPurpose with
       | .established => some .art240TraffickingWomenOrChildren
       | _ => none
     else if f.underGuiseOfMarriageIntroduction then
       match f.withheldIdRestrictedLibertyOrExploitedHelplessnessAgainstWill,
             f.colludedWithWomanToDefraudLargeAmount with
       | .established, .negated => some .art240TraffickingWomenOrChildren
       | .negated, .established => some .art266MarriageCollusionFraud
       | _, _ => none
     else none⟩
/-- 《刑法》第240条第1、2款联读《法释〔2016〕28号》第1、9条拐卖妇女、儿童三档法定刑模型：基础档 `60..120` 个月并处罚金；具备八项情形之一（含拐卖 `≥ 3` 人，或对 `< 6` 周岁婴幼儿偷盗、以及采取欺骗利诱手段使其脱离监护人或看护人拟制为“偷盗婴幼儿”）升入 `≥ 120` 个月或无期徒刑并处罚金或没收财产；情节特别严重的处死刑并处没收财产。 -/
@[legal_model] def evaluateArt240HumanTrafficking :
    LegalModel (Art240TraffickingFacts → Option PersonalRightsSentenceBand) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "1"
        "拐卖妇女、儿童的，处五年以上十年以下有期徒刑，并处罚金；有下列情形之一的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产；情节特别严重的，处死刑，并处没收财产："
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "2"
         "拐卖妇女、儿童是指以出卖为目的，有拐骗、绑架、收买、贩卖、接送、中转妇女、儿童的行为之一的。",
        .relatedProvision, "第240条第2款六类拐卖实行行为与出卖目的。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "1.2"
         "（二）拐卖妇女、儿童三人以上的；",
        .relatedProvision, "拐卖妇女、儿童三人以上的升入十年以上或无期徒刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 240 "1.6"
         "（六）以出卖为目的，偷盗婴幼儿的；",
        .relatedProvision, "以出卖为目的偷盗婴幼儿的升入十年以上或无期徒刑。"⟩,
       ⟨⟨⟨.pending "fashi_2016_28" "最高人民法院关于审理拐卖妇女儿童犯罪案件具体应用法律若干问题的解释",
         "2017-01-01", 1, "1"⟩,
         "对婴幼儿采取欺骗、利诱等手段使其脱离监护人或者看护人的，视为刑法第二百四十条第一款第（六）项规定的“偷盗婴幼儿”。"⟩,
        .authoritativeInterpretation, "对婴幼儿采取欺骗、利诱等手段使其脱离监护人或者看护人的，视为“偷盗婴幼儿”。"⟩,
       ⟨⟨⟨.pending "fashi_2016_28" "最高人民法院关于审理拐卖妇女儿童犯罪案件具体应用法律若干问题的解释",
         "2017-01-01", 9, "1"⟩,
         "刑法第二百四十条、第二百四十一条规定的儿童，是指不满十四周岁的人。其中，不满一周岁的为婴儿，一周岁以上不满六周岁的为幼儿。"⟩,
        .authoritativeInterpretation, "婴儿（`< 1`）与幼儿（`1 ≤ age < 6`）合称婴幼儿，严格限定于 `< 6` 周岁。"⟩]
     methods := [.literal, .systematic]
     conclusion := "拐卖1至2人且无八项加重情节的处五至十年并处罚金；一旦人数达3人或对不满6周岁婴幼儿实施偷盗/欺骗利诱脱离监护人即直升十年以上或无期徒刑；情节特别严重的处死刑并处没收财产。"
     scopeNote := "第240条第1款第3项拐卖人奸淫被拐卖妇女已吸收为本罪升档情节，不另与强奸罪数罪并罚。"
     externalFacts := ["出卖目的、拐卖人数、被害婴幼儿实足周岁及是否欺骗利诱脱离监护人或看护人。"] },
   fun f =>
     match f.purposeToSellEstablished, f.traffickingAct with
     | .established, some _ =>
       if f.victimCount < 1 then none
       else
         let deemedInfantStealing :=
           (f.secretlyStoleVictim || f.deceivedOrLuredAwayFromGuardian) &&
           decide (f.youngestVictimAgeYears < 6)
         let hasAggravation :=
           f.isGroupRingleader || decide (3 ≤ f.victimCount) ||
           f.rapedTraffickedWoman || f.luredOrForcedProstitution ||
           f.violentCoerciveOrAnestheticKidnap || deemedInfantStealing ||
           f.causedSeriousInjuryDeathOrSevere || f.soldAbroad
         if f.especiallySeriousPlot && hasAggravation then
           some ⟨.deathPenaltyOnly, .mandatoryConfiscation, false, false⟩
         else if hasAggravation then
           some ⟨.tenYearsOrMoreOrLife, .mandatoryFineOrConfiscation, false, false⟩
         else
           some ⟨.fiveToTenYearsFixedTerm, .mandatoryFine, false, false⟩
     | _, _ => none⟩
/-- 《刑法》第241条第1至6款（《刑法修正案（九）》改革）联读《法释〔2016〕28号》第4至8条收买犯罪裁断模型：多名家庭成员亲友参与时对起主要作用人员追究刑责（解释第8条）；收买后又出卖的转定第240条拐卖罪（第5款）；并犯强奸、非法拘禁、伤害侮辱、组织强迫卖淫乞讨、阻碍解救的必数罪并罚（第2至4款及解释第6、7条）；单纯收买一律构成犯罪且绝对不允许免除刑责（`completeExemptionAllowed = false`），无虐待且未藏匿转移阻碍解救儿童的仅“可以从轻处罚”，尊重妇女意愿或已形成稳定婚姻自愿留居（解释第5条）的仅“可以从轻或者减轻处罚”。 -/
@[legal_model] def evaluateArt241BuyingAbductedVictim :
    LegalModel (Art241BuyerFacts → Option Art241BuyerEvaluation) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 241 "6"
        "收买被拐卖的妇女、儿童，对被买儿童没有虐待行为，不阻碍对其进行解救的，可以从轻处罚；按照被买妇女的意愿，不阻碍其返回原居住地的，可以从轻或者减轻处罚。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 241 "1"
         "收买被拐卖的妇女、儿童的，处三年以下有期徒刑、拘役或者管制。",
        .relatedProvision, "收买被拐卖的妇女、儿童处三年以下有期徒刑、拘役或者管制。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 241 "2"
         "收买被拐卖的妇女，强行与其发生性关系的，依照本法第二百三十六条的规定定罪处罚。",
        .relatedProvision, "强行与被买妇女发生性关系的依第236条强奸罪定罪处罚。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 241 "3"
         "收买被拐卖的妇女、儿童，非法剥夺、限制其人身自由或者有伤害、侮辱等犯罪行为的，依照本法的有关规定定罪处罚。",
        .relatedProvision, "非法剥夺限制人身自由或有伤害、侮辱等犯罪行为的依有关规定定罪处罚。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 241 "4"
         "收买被拐卖的妇女、儿童，并有第二款、第三款规定的犯罪行为的，依照数罪并罚的规定处罚。",
        .relatedProvision, "收买并有第2、3款犯罪行为的依照数罪并罚的规定处罚。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 241 "5"
         "收买被拐卖的妇女、儿童又出卖的，依照本法第二百四十条的规定定罪处罚。",
        .relatedProvision, "收买后又出卖的依照第240条拐卖妇女、儿童罪定罪处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2016_28" "最高人民法院关于审理拐卖妇女儿童犯罪案件具体应用法律若干问题的解释",
         "2017-01-01", 4, "1"⟩,
         "在国家机关工作人员排查来历不明儿童或者进行解救时，将所收买的儿童藏匿、转移或者实施其他妨碍解救行为，经说服教育仍不配合的，属于刑法第二百四十一条第六款规定的“阻碍对其进行解救”。"⟩,
        .authoritativeInterpretation, "排查或解救时藏匿、转移儿童经说服教育仍不配合的属于“阻碍对其进行解救”。"⟩,
       ⟨⟨⟨.pending "fashi_2016_28" "最高人民法院关于审理拐卖妇女儿童犯罪案件具体应用法律若干问题的解释",
         "2017-01-01", 5, "1"⟩,
         "收买被拐卖的妇女，业已形成稳定的婚姻家庭关系，解救时被买妇女自愿继续留在当地共同生活的，可以视为“按照被买妇女的意愿，不阻碍其返回原居住地”。"⟩,
        .authoritativeInterpretation, "形成稳定婚姻家庭关系且解救时被买妇女自愿继续留在当地共同生活的视为不阻碍返回原居住地。"⟩,
       ⟨⟨⟨.pending "fashi_2016_28" "最高人民法院关于审理拐卖妇女儿童犯罪案件具体应用法律若干问题的解释",
         "2017-01-01", 6, "1"⟩,
         "收买被拐卖的妇女、儿童后又组织、强迫卖淫或者组织乞讨、进行违反治安管理活动等构成其他犯罪的，依照数罪并罚的规定处罚。"⟩,
        .authoritativeInterpretation, "收买后又组织强迫卖淫或组织乞讨等构成其他犯罪的数罪并罚。"⟩,
       ⟨⟨⟨.pending "fashi_2016_28" "最高人民法院关于审理拐卖妇女儿童犯罪案件具体应用法律若干问题的解释",
         "2017-01-01", 7, "1"⟩,
         "收买被拐卖的妇女、儿童，又以暴力、威胁方法阻碍国家机关工作人员解救被收买的妇女、儿童，或者聚众阻碍国家机关工作人员解救被收买的妇女、儿童，构成妨害公务罪、聚众阻碍解救被收买的妇女、儿童罪的，依照数罪并罚的规定处罚。"⟩,
        .authoritativeInterpretation, "收买后又以暴力威胁阻碍解救或聚众阻碍解救构成犯罪的数罪并罚。"⟩,
       ⟨⟨⟨.pending "fashi_2016_28" "最高人民法院关于审理拐卖妇女儿童犯罪案件具体应用法律若干问题的解释",
         "2017-01-01", 8, "1"⟩,
         "出于结婚目的收买被拐卖的妇女，或者出于抚养目的收买被拐卖的儿童，涉及多名家庭成员、亲友参与的，对其中起主要作用的人员应当依法追究刑事责任。"⟩,
        .authoritativeInterpretation, "结婚或抚养目的收买涉及多名家庭成员亲友参与的，对其中起主要作用的人员依法追究刑事责任。"⟩]
     methods := [.literal, .systematic]
     conclusion := "凡对收买起主要作用的买主一律构成犯罪且无第241条免责空间（`completeExemptionAllowed = false`）：收买儿童从宽上限锁死在“可以从轻处罚”，收买妇女从宽上限锁死在“可以从轻或者减轻处罚”，且任何并发强奸、拘禁、伤害、组织卖淫或暴力阻碍解救均强制触发数罪并罚。"
     scopeNote := "多名家庭成员、亲友参与收买中非起主要作用的一般参与亲友，依《法释〔2016〕28号》第8条不作为追诉重点对象（返回 `none`）。"
     externalFacts := ["收买实行及家庭主次作用、是否再次出卖、是否藏匿转移阻碍解救、被买妇女真实意愿及并发侵害事实。"] },
   fun f =>
     match f.buyingEstablished with
     | .established =>
       if f.multiFamilyInvolvement && !f.playedPrincipalRoleInFamilyBuying then
         none
       else if f.resoldBoughtVictim then
         match f.resaleBandIfConverted with
         | some b240 =>
           some ⟨.art240TraffickingWomenOrChildren, b240, true, false, .noStatutoryArt241Para6Leniency⟩
         | none => none
       else
         let hasConcurrentCrime :=
           f.forciblyHadSexWithBoughtWoman || f.illegallyDeprivedLibertyInjuredOrInsulted ||
           f.organizedProstitutionOrBeggingCrime || f.violentlyOrMobObstructedOfficialRescueCrime
         let baseBand : PersonalRightsSentenceBand :=
           ⟨.upToThreeYearsDetentionOrSurveillance, .noPropertyPenalty, false, false⟩
         if f.victimIsChildUnder14 then
           match f.maltreatedBoughtChild with
           | .undetermined => none
           | .established =>
             let route := if hasConcurrentCrime then
               TraffickingBuyerObstructionRoute.art241CumulativePunishmentWithOtherCrimes
             else
               TraffickingBuyerObstructionRoute.art241SingleBuyingConviction
             some ⟨route, baseBand, true, false, .noStatutoryArt241Para6Leniency⟩
           | .negated =>
             let obstructed :=
               f.hidOrTransferredChildRefusingPersuasionDuringRescue || f.otherwiseObstructedChildRescue
             let cap := if obstructed || hasConcurrentCrime then
               Art241BuyerLeniencyCap.noStatutoryArt241Para6Leniency
             else
               Art241BuyerLeniencyCap.discretionaryLighterOnlyForChild
             let route := if hasConcurrentCrime then
               TraffickingBuyerObstructionRoute.art241CumulativePunishmentWithOtherCrimes
             else
               TraffickingBuyerObstructionRoute.art241SingleBuyingConviction
             some ⟨route, baseBand, true, false, cap⟩
         else
           let nonObstructWoman :=
             !f.obstructedWomanReturnAgainstWill ||
             f.formedStableMarriageAndWomanVoluntarilyStaysAtRescue
           let cap := if nonObstructWoman && !hasConcurrentCrime then
             Art241BuyerLeniencyCap.discretionaryLighterOrMitigatedForWoman
           else
             Art241BuyerLeniencyCap.noStatutoryArt241Para6Leniency
           let route := if hasConcurrentCrime then
             TraffickingBuyerObstructionRoute.art241CumulativePunishmentWithOtherCrimes
           else
             TraffickingBuyerObstructionRoute.art241SingleBuyingConviction
           some ⟨route, baseBand, true, false, cap⟩
     | _ => none⟩
/-- 《刑法》第242条第1、2款阻碍解救被收买的妇女、儿童三向分流模型：聚众阻碍解救的首要分子定第242条第2款本罪（处五年以下有期徒刑或拘役 `0..60` 个月）；个人阻碍或聚众其他参与者使用暴力、威胁方法的定第277条妨害公务罪（处三年以下有期徒刑、拘役、管制或罚金 `0..36` 个月）；未使用暴力、威胁方法的聚众一般参与者不依第242条定罪。 -/
@[legal_model] def evaluateArt242RescueObstruction :
    LegalModel (Art242ObstructionFacts → Option (TraffickingBuyerObstructionRoute × PersonalRightsCustodialTier)) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 242 "2"
        "聚众阻碍国家机关工作人员解救被收买的妇女、儿童的首要分子，处五年以下有期徒刑或者拘役；其他参与者使用暴力、威胁方法的，依照前款的规定处罚。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 242 "1"
         "以暴力、威胁方法阻碍国家机关工作人员解救被收买的妇女、儿童的，依照本法第二百七十七条的规定定罪处罚。",
        .relatedProvision, "以暴力、威胁方法阻碍国家机关工作人员解救被收买的妇女、儿童的依照第277条妨害公务罪定罪处罚。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第242条对聚众首要分子配置更高五年上限（`0..60` 个月），对暴力威胁一般参与者转依第277条妨害公务罪（`0..36` 个月），对未使用暴力威胁的一般参与者予以出罪分流。"
     scopeNote := "若阻碍人同时系收买人本人，另依《法释〔2016〕28号》第7条与收买罪实行数罪并罚。"
     externalFacts := ["是否系聚众首要分子及是否使用暴力、威胁方法阻碍国家机关工作人员解救。"] },
   fun f =>
     match f.obstructingStateOrganRescueEstablished with
     | .established =>
       if f.isMobObstructionRingleader then
         some (.art242Para2MobObstructionRingleader, .upToFiveYearsOrDetention)
       else if f.usedViolenceOrThreat then
         some (.art277ViolentOrThreatObstruction, .upToThreeYearsOrDetention)
       else
         none
     | _ => none⟩
/-- 定理 19：《法释〔2016〕28号》第9、10条婴儿（`< 1`）、幼儿（`1 ≤ age < 6`）、儿童（`6 ≤ age < 14`）及非儿童（`≥ 14`）充要刻画与 `0/1`、`5/6`、`13/14` 周岁及施行日 `20170101` 精确边界。 -/
theorem fashi2016_28_art9_childInfantToddler_ageBoundaries_iff (age : Nat) :
    (classifyTraffickingChildAgeStage.expected age = some .infantUnderOneYear ↔ age < 1) ∧
    (classifyTraffickingChildAgeStage.expected age = some .toddlerOneToUnderSixYears ↔ 1 ≤ age ∧ age < 6) ∧
    (classifyTraffickingChildAgeStage.expected age = some .childSixToUnderFourteenYears ↔ 6 ≤ age ∧ age < 14) ∧
    (classifyTraffickingChildAgeStage.expected age = none ↔ 14 ≤ age) ∧
    classifyTraffickingChildAgeStage.expected 0 = some .infantUnderOneYear ∧
    classifyTraffickingChildAgeStage.expected 1 = some .toddlerOneToUnderSixYears ∧
    classifyTraffickingChildAgeStage.expected 5 = some .toddlerOneToUnderSixYears ∧
    classifyTraffickingChildAgeStage.expected 6 = some .childSixToUnderFourteenYears ∧
    classifyTraffickingChildAgeStage.expected 13 = some .childSixToUnderFourteenYears ∧
    classifyTraffickingChildAgeStage.expected 14 = none ∧
    fashi2016_28TemporallyApplicable.expected 20170100 = false ∧
    fashi2016_28TemporallyApplicable.expected 20170101 = true := by
  refine ⟨?_, ?_, ?_, ?_, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩ <;>
  · dsimp only [classifyTraffickingChildAgeStage]
    split
    · simp; omega
    · split
      · simp; omega
      · split
        · simp; omega
        · simp; omega

/-- 定理 20：第240条拐卖妇女、儿童三档法定刑阶梯、`2` 人 vs `3` 人升档边界，以及《法释〔2016〕28号》第1条“采取欺骗、利诱等手段使婴幼儿（`< 6` 周岁，`5` 周岁 vs `6` 周岁）脱离监护人或看护人视为偷盗婴幼儿”直升十年以上重刑定理。 -/
theorem art240Trafficking_threeTierLadder_count3_and_fashi2016_28_deemedInfantStealing_iff :
    -- 1. 拐卖 1..2 人且无加重：60..120 个月 + 罚金；满 3 人即升 ≥120 个月/无期 + 罚金或没收财产
    evaluateArt240HumanTrafficking.expected
      ⟨.established, some .peddleSell, 2, 20, false, false, false, false, false, false, false, false, false⟩ =
      some ⟨.fiveToTenYearsFixedTerm, .mandatoryFine, false, false⟩ ∧
    evaluateArt240HumanTrafficking.expected
      ⟨.established, some .peddleSell, 3, 20, false, false, false, false, false, false, false, false, false⟩ =
      some ⟨.tenYearsOrMoreOrLife, .mandatoryFineOrConfiscation, false, false⟩ ∧
    -- 2. 欺骗利诱脱离监护人在 5 周岁（幼儿）视为“偷盗婴幼儿”直升 ≥120 个月/无期；在 6 周岁（非婴幼儿）无其他加重时留 60..120 个月
    evaluateArt240HumanTrafficking.expected
      ⟨.established, some .abductByDeception, 1, 5, false, true, false, false, false, false, false, false, false⟩ =
      some ⟨.tenYearsOrMoreOrLife, .mandatoryFineOrConfiscation, false, false⟩ ∧
    evaluateArt240HumanTrafficking.expected
      ⟨.established, some .abductByDeception, 1, 6, false, true, false, false, false, false, false, false, false⟩ =
      some ⟨.fiveToTenYearsFixedTerm, .mandatoryFine, false, false⟩ ∧
    -- 3. 0 人无效输入门禁与情节特别严重最高档（绝对死刑 + 必并处没收财产）
    evaluateArt240HumanTrafficking.expected
      ⟨.established, some .peddleSell, 0, 20, false, false, false, false, false, false, false, false, false⟩ =
      none ∧
    evaluateArt240HumanTrafficking.expected
      ⟨.established, some .kidnapForSale, 3, 4, true, false, true, false, false, true, true, false, true⟩ =
      some ⟨.deathPenaltyOnly, .mandatoryConfiscation, false, false⟩ := by
  decide

/-- 定理 21：《法释〔2016〕28号》第2、3条医疗/福利机构工作人员以非法获利为目的出卖儿童（定拐卖儿童罪）及借介绍婚姻违背妇女意志出卖（定拐卖妇女罪）与串通骗婚骗财（定诈骗罪）充要分流定理。 -/
theorem fashi2016_28_arts2And3_medicalWelfareSale_vs_marriageFraudCollusion_routing_iff
    (f : Fashi2016SpecialSaleFacts) :
    (evaluateFashi2016_28SpecialSaleRouting.expected f = some .art240TraffickingWomenOrChildren ↔
      (f.isMedicalOrWelfareStaffSellingCaredChild = true ∧ f.forIllegalProfitPurpose = .established) ∨
      (f.isMedicalOrWelfareStaffSellingCaredChild = false ∧
       f.underGuiseOfMarriageIntroduction = true ∧
       f.withheldIdRestrictedLibertyOrExploitedHelplessnessAgainstWill = .established ∧
       f.colludedWithWomanToDefraudLargeAmount = .negated)) ∧
    (evaluateFashi2016_28SpecialSaleRouting.expected f = some .art266MarriageCollusionFraud ↔
      f.isMedicalOrWelfareStaffSellingCaredChild = false ∧
      f.underGuiseOfMarriageIntroduction = true ∧
      f.withheldIdRestrictedLibertyOrExploitedHelplessnessAgainstWill = .negated ∧
      f.colludedWithWomanToDefraudLargeAmount = .established) := by
  rcases f with ⟨med, prof, mar, against, coll⟩
  constructor <;>
    cases med <;> cases prof <;> cases mar <;> cases against <;> cases coll <;> decide

/-- 定理 22（《刑法修正案（九）》第241条第6款废除买主免责核心定理与《法释〔2016〕28号》第4、5、8条边界）：
1. 对**任意**经裁断入罪的收买案件 `f`，恒有 `out.isCriminalConviction = true` 且 `out.completeExemptionAllowed = false`（彻底废除原“可以不追究刑事责任”）；
2. 收买儿童无虐待且未阻碍解救时最高仅允许 `discretionaryLighterOnlyForChild`（可以从轻，不含减轻），一旦在排查解救时藏匿、转移儿童经说服教育仍不配合（解释第4条）即剥夺第6款从轻资格；
3. 收买妇女尊重其意愿或已形成稳定婚姻且解救时自愿留居（解释第5条）时最高允许 `discretionaryLighterOrMitigatedForWoman`（可以从轻或者减轻，仍不允许免责）；家庭多人参与中非主要作用人员依解释第8条分流。 -/
theorem art241BuyerLiability_amendmentIX_neverExempt_childLighter_vs_womanMitigated_iff
    (f : Art241BuyerFacts) :
    (∀ out, evaluateArt241BuyingAbductedVictim.expected f = some out →
      out.isCriminalConviction = true ∧ out.completeExemptionAllowed = false) ∧
    -- 儿童无虐待无阻碍：仅可以从轻处罚；一旦藏匿转移拒不配合（解释第4条）即失去从轻资格
    evaluateArt241BuyingAbductedVictim.expected
      ⟨.established, false, true, false, none, true, .negated, false, false, false, false, false, false, false, false⟩ =
      some ⟨.art241SingleBuyingConviction,
        ⟨.upToThreeYearsDetentionOrSurveillance, .noPropertyPenalty, false, false⟩,
        true, false, .discretionaryLighterOnlyForChild⟩ ∧
    evaluateArt241BuyingAbductedVictim.expected
      ⟨.established, false, true, false, none, true, .negated, true, false, false, false, false, false, false, false⟩ =
      some ⟨.art241SingleBuyingConviction,
        ⟨.upToThreeYearsDetentionOrSurveillance, .noPropertyPenalty, false, false⟩,
        true, false, .noStatutoryArt241Para6Leniency⟩ ∧
    -- 妇女形成稳定婚姻且解救时自愿继续留居（解释第5条）：可以从轻或者减轻处罚，但仍不免责
    evaluateArt241BuyingAbductedVictim.expected
      ⟨.established, true, true, false, none, false, .negated, false, false, true, true, false, false, false, false⟩ =
      some ⟨.art241SingleBuyingConviction,
        ⟨.upToThreeYearsDetentionOrSurveillance, .noPropertyPenalty, false, false⟩,
        true, false, .discretionaryLighterOrMitigatedForWoman⟩ ∧
    -- 家庭多名成员参与中非起主要作用人员（解释第8条）
    evaluateArt241BuyingAbductedVictim.expected
      ⟨.established, true, false, false, none, true, .negated, false, false, false, false, false, false, false, false⟩ =
      none := by
  refine ⟨?_, by decide, by decide, by decide, by decide⟩
  intro out hEval
  dsimp only [evaluateArt241BuyingAbductedVictim] at hEval
  split at hEval
  · split at hEval
    · contradiction
    · split at hEval
      · split at hEval
        · injection hEval with hEq; subst hEq; exact ⟨rfl, rfl⟩
        · contradiction
      · split at hEval
        · split at hEval
          · contradiction
          · injection hEval with hEq; subst hEq; exact ⟨rfl, rfl⟩
          · injection hEval with hEq; subst hEq; exact ⟨rfl, rfl⟩
        · injection hEval with hEq; subst hEq; exact ⟨rfl, rfl⟩
  · contradiction

/-- 定理 23：第241条第2至5款及《法释〔2016〕28号》第6、7条收买后再次出卖（转化为第240条拐卖罪）与收买后并发强奸、非法拘禁/伤害/侮辱、组织卖淫/乞讨、暴力/聚众阻碍解救（强制数罪并罚且剥夺第6款从宽）充要定理。 -/
theorem art241Buyer_resaleConversion_vs_concurrentCrimes_cumulativePunishment_iff
    (rape imprison prost obstruct : Bool)
    (hAny : rape = true ∨ imprison = true ∨ prost = true ∨ obstruct = true) :
    evaluateArt241BuyingAbductedVictim.expected
      ⟨.established, false, true, true,
       some ⟨.fiveToTenYearsFixedTerm, .mandatoryFine, false, false⟩,
       false, .negated, false, false, false, false, false, false, false, false⟩ =
      some ⟨.art240TraffickingWomenOrChildren,
        ⟨.fiveToTenYearsFixedTerm, .mandatoryFine, false, false⟩,
        true, false, .noStatutoryArt241Para6Leniency⟩ ∧
    evaluateArt241BuyingAbductedVictim.expected
      ⟨.established, false, true, false, none, false, .negated,
       false, false, false, true, rape, imprison, prost, obstruct⟩ =
      some ⟨.art241CumulativePunishmentWithOtherCrimes,
        ⟨.upToThreeYearsDetentionOrSurveillance, .noPropertyPenalty, false, false⟩,
        true, false, .noStatutoryArt241Para6Leniency⟩ := by
  constructor
  · decide
  · cases rape <;> cases imprison <;> cases prost <;> cases obstruct <;>
      simp_all [evaluateArt241BuyingAbductedVictim]

/-- 定理 24：第242条第1、2款阻碍解救被收买妇女、儿童三向分流充要定理（聚众首要分子 `0..60` 个月 vs 暴力威胁参与者定妨害公务罪 `0..36` 个月 vs 无暴力威胁一般参与者不入第242条之罪）。 -/
theorem art242RescueObstruction_ringleader_vs_violentParticipant_vs_nonViolentParticipant_iff
    (f : Art242ObstructionFacts) :
    (evaluateArt242RescueObstruction.expected f =
      some (.art242Para2MobObstructionRingleader, .upToFiveYearsOrDetention) ↔
      f.obstructingStateOrganRescueEstablished = .established ∧
      f.isMobObstructionRingleader = true) ∧
    (evaluateArt242RescueObstruction.expected f =
      some (.art277ViolentOrThreatObstruction, .upToThreeYearsOrDetention) ↔
      f.obstructingStateOrganRescueEstablished = .established ∧
      f.isMobObstructionRingleader = false ∧
      f.usedViolenceOrThreat = true) ∧
    (f.obstructingStateOrganRescueEstablished = .established ∧
      f.isMobObstructionRingleader = false ∧
      f.usedViolenceOrThreat = false →
      evaluateArt242RescueObstruction.expected f = none) := by
  rcases f with ⟨est, lead, viol⟩
  refine ⟨?_, ?_, ?_⟩ <;>
    cases est <;> cases lead <;> cases viol <;> decide

/-- 定理 25（跨章体系综合对偶定理）：
1. 针对正在进行的强奸、绑架、抢劫、杀人防卫致不法侵害人死亡（第20条第3款）零刑事责任 vs 非特殊暴力犯罪明显超限致重大损害（第20条第2款）必减免刑责；
2. 普通主体非法拘禁使用暴力致死转第232条（无强制从重标记） vs 司法工作人员刑讯逼供/暴力取证致死转第232条且**必从重处罚**（第247条）；
3. 拐卖妇女过程中奸淫被拐卖妇女作为第240条第1款第3项一罪升档（`≥ 120` 个月/无期） vs 收买被拐卖妇女后强行发生性关系依第241条第2、4款实行**收买罪+强奸罪数罪并罚**。 -/
theorem crossChapter_personalRights_aggravation_and_conversion_synthesis :
    -- 1. 针对正在进行的绑架/强奸实施致命防卫（第20条第3款）：零刑事责任
    (evaluateArt20SelfDefense.expected
      ⟨some .otherPersonRights, .established, .established, .established,
       .established, some .kidnapping, .established, .established, .established⟩ =
      some ⟨.specialDefenseExempt, .established, false⟩) ∧
    -- 2. 第238条第2款暴力致死转第232条 vs 第247条刑讯逼供致死转第232条且必从重处罚
    (evaluateArt238FalseImprisonment.expected
      ⟨.established, false, false, false, .established, .victimDeath⟩ =
      some ⟨.art232ConvertedIntentionalHomicide,
        ⟨.tenYearsOrMoreLifeOrDeath, .noPropertyPenalty, false, false⟩⟩) ∧
    (evaluateArt247JudicialTorture.expected
      ⟨.established, .established, some .extortingConfessionByTorture, .victimDeath⟩ =
      some ⟨.art232IntentionalHomicide,
        ⟨.tenYearsOrMoreLifeOrDeath, .noPropertyPenalty, true, false⟩⟩) ∧
    -- 3. 拐卖人奸淫被拐卖妇女（第240条一罪升入十年以上/无期） vs 收买人强奸被买妇女（第241条第4款数罪并罚）
    (evaluateArt240HumanTrafficking.expected
      ⟨.established, some .peddleSell, 1, 22, false, false, false, true, false, false, false, false, false⟩ =
      some ⟨.tenYearsOrMoreOrLife, .mandatoryFineOrConfiscation, false, false⟩) ∧
    (evaluateArt241BuyingAbductedVictim.expected
      ⟨.established, false, true, false, none, false, .negated, false, false, false, false, true, false, false, false⟩ =
      some ⟨.art241CumulativePunishmentWithOtherCrimes,
        ⟨.upToThreeYearsDetentionOrSurveillance, .noPropertyPenalty, false, false⟩,
        true, false, .noStatutoryArt241Para6Leniency⟩) := by
  decide
-- 编译期枚举完整性与全部 43 个法律模型法源条号、增设号及款项定位回归核验。
example :
    personalRightsCustodialTiers.expected = [.upToThreeYearsFixedTerm, .upToThreeYearsOrDetention, .upToThreeYearsDetentionOrSurveillance, .upToThreeYearsOrPoliticalDeprivation, .upToFiveYearsFixedTerm, .upToFiveYearsOrDetention, .threeToSevenYearsFixedTerm, .threeToTenYearsFixedTerm, .fiveToTenYearsFixedTerm, .fiveToFifteenYearsFixedTerm, .tenToFifteenYearsFixedTerm, .tenYearsOrMoreOrLife, .tenYearsOrMoreLifeOrDeath, .lifeOrDeathOnly, .deathPenaltyOnly] ∧
    personalRightsPropertyPenalties.expected = [.noPropertyPenalty, .mandatoryFine, .mandatoryFineOrConfiscation, .mandatoryConfiscation] ∧
    protectedRightDomains.expected = [.stateInterest, .publicInterest, .selfRights, .otherPersonRights] ∧
    specialDefenseViolentCrimes.expected = [.violentAssault, .homicide, .robbery, .rape, .kidnapping, .otherLifeEndangeringViolentCrime] ∧
    selfDefenseOutcomes.expected = [.notJustifiableDefense, .ordinaryJustifiableDefenseExempt, .specialDefenseExempt, .excessiveDefenseMandatoryMitigationOrExemption] ∧
    homicideInjuryFaultKinds.expected = [.intentionalHomicide, .negligentCausingDeath, .intentionalBodilyInjury, .negligentSeriousInjury] ∧
    bodilyHarmSeverities.expected = [.noCriminalInjury, .minorInjury, .disablingOrSeriousInjury, .cruelMeansSevereDisability, .victimDeath] ∧
    art247JudicialCoercionModes.expected = [.extortingConfessionByTorture, .extractingTestimonyByViolence] ∧
    homicideInjuryCharges.expected = [.art232IntentionalHomicide, .art233NegligentDeath, .art234IntentionalInjury, .art235NegligentSeriousInjury, .art247TortureOrViolentTestimony] ∧
    sexualOffenceAgeBands.expected = [.underTenChild, .tenToUnderFourteenChild, .fourteenToUnderSixteenMinor, .sixteenToUnderEighteenMinor, .adultEighteenOrOlder] ∧
    specialCareDutyRoles.expected = [.guardianship, .adoption, .caretaking, .education, .medicalCare, .cohabitingDeFactoCaregiver] ∧
    art236AggravationProngs.expected = [.item1_flagrantPlot, .item2_multipleVictims, .item3_publicInCrowd, .item4_gangRapeTwoOrMore, .item5_underTenOrChildHarm, .item6_seriousInjuryDeathOrSevere] ∧
    art237ChildMolestationProngs.expected = [.item1_multipleOrRepeated, .item2_mobOrPublicFlagrant, .item3_childHarmOrSevereConsequence, .item4_flagrantMeansOrPlot] ∧
    sexualOffenceChargeRoutes.expected = [.art236RapeOrChildRape, .art236_1CareDutySexualAssault, .art237ForcibleIndecency, .art237ChildMolestation, .art365OrganizingObscenePerformanceHeavier, .art234Or232InjuryHomicideHeavier] ∧
    detentionOrKidnappingPurposes.expected = [.ordinaryIllegalDetention, .debtCollectionDetention, .ransomExtortionKidnapping, .hostageTakingKidnapping, .ransomStealingInfantOrToddler] ∧
    kidnappingConcurrentRobberyTargets.expected = [.sameKidnappedVictim, .anotherThirdPerson] ∧
    detentionKidnappingDispositionRoutes.expected = [.art238FalseImprisonment, .art234ConvertedIntentionalInjury, .art232ConvertedIntentionalHomicide, .art239SingleKidnapping, .art239AndArt263Cumulative] ∧
    traffickingChildAgeStages.expected = [.infantUnderOneYear, .toddlerOneToUnderSixYears, .childSixToUnderFourteenYears] ∧
    art240TraffickingActs.expected = [.abductByDeception, .kidnapForSale, .buyForResale, .peddleSell, .pickUpEscort, .transferRelay] ∧
    art240AggravationProngs.expected = [.item1_groupRingleader, .item2_threeOrMoreVictims, .item3_rapingTraffickedWoman, .item4_luringOrForcingProstitution, .item5_violentCoerciveAnestheticKidnap, .item6_stealingInfantOrToddler, .item7_seriousInjuryDeathOrSevere, .item8_sellingAbroad] ∧
    art241BuyerLeniencyCaps.expected = [.noStatutoryArt241Para6Leniency, .discretionaryLighterOnlyForChild, .discretionaryLighterOrMitigatedForWoman] ∧
    traffickingBuyerObstructionRoutes.expected = [.art240TraffickingWomenOrChildren, .art266MarriageCollusionFraud, .art241SingleBuyingConviction, .art241CumulativePunishmentWithOtherCrimes, .art242Para2MobObstructionRingleader, .art277ViolentOrThreatObstruction] := by
  repeat (first | constructor | rfl)

example :
    let positions := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (r.source :: r.supporting.map (·.source)).map fun t =>
        (t.provision.article, t.provision.paragraph)
    [personalRightsCustodialTiers.reading,
     personalRightsPropertyPenalties.reading,
     personalRightsFixedTermBounds.reading,
     personalRightsMonthsWithinTier.reading,
     personalRightsLifeDeathEligibility.reading,
     protectedRightDomains.reading,
     specialDefenseViolentCrimes.reading,
     selfDefenseOutcomes.reading,
     qualifiesArt20DefensePrerequisite.reading,
     qualifiesArt20ExcessiveDefense.reading,
     evaluateArt20SelfDefense.reading,
     homicideInjuryFaultKinds.reading,
     bodilyHarmSeverities.reading,
     art247JudicialCoercionModes.reading,
     homicideInjuryCharges.reading,
     evaluateHomicideInjurySpectrum.reading,
     evaluateArt247JudicialTorture.reading,
     sexualOffenceAgeBands.reading,
     classifySexualOffenceAgeBand.reading,
     fashi2023_3TemporallyApplicable.reading,
     specialCareDutyRoles.reading,
     art236AggravationProngs.reading,
     art237ChildMolestationProngs.reading,
     sexualOffenceChargeRoutes.reading,
     evaluateArt236And236_1SexualAssault.reading,
     evaluateArt237MolestationAndOnline.reading,
     evaluateFashi2023_3CollateralRules.reading,
     detentionOrKidnappingPurposes.reading,
     kidnappingConcurrentRobberyTargets.reading,
     detentionKidnappingDispositionRoutes.reading,
     evaluateArt238FalseImprisonment.reading,
     evaluateArt239KidnappingAndRobbery.reading,
     fashi2016_28TemporallyApplicable.reading,
     traffickingChildAgeStages.reading,
     classifyTraffickingChildAgeStage.reading,
     art240TraffickingActs.reading,
     art240AggravationProngs.reading,
     art241BuyerLeniencyCaps.reading,
     traffickingBuyerObstructionRoutes.reading,
     evaluateFashi2016_28SpecialSaleRouting.reading,
     evaluateArt240HumanTrafficking.reading,
     evaluateArt241BuyingAbductedVictim.reading,
     evaluateArt242RescueObstruction.reading].map positions =
    [[(232, "1"), (233, "1"), (234, "1"), (234, "2"), (235, "1"), (237, "1"), (237, "2"), (237, "3"), (238, "1"), (238, "2"), (239, "1"), (239, "2"), (240, "1")],
     [(239, "1"), (234, "1"), (239, "2"), (240, "1")],
     [(99, "1"), (232, "1"), (233, "1"), (237, "3"), (238, "2"), (239, "2"), (240, "1")],
     [(99, "1"), (239, "2"), (240, "1")],
     [(239, "2"), (232, "1"), (238, "2"), (239, "1"), (240, "1")],
     [(20, "1")],
     [(20, "3")],
     [(20, "1"), (20, "2"), (20, "3")],
     [(20, "1")],
     [(20, "2"), (20, "1"), (20, "3")],
     [(20, "3"), (20, "1"), (20, "2")],
     [(232, "1"), (233, "1"), (234, "1"), (235, "1")],
     [(234, "2"), (234, "1"), (247, "1")],
     [(247, "1")],
     [(247, "1"), (232, "1"), (233, "1"), (234, "1"), (235, "1")],
     [(234, "2"), (232, "1"), (233, "1"), (234, "1"), (235, "1")],
     [(247, "1"), (234, "2"), (232, "1")],
     [((.inserted 236 1), "1"), (236, "1"), (236, "2"), (236, "3.5"), (1, "2")],
     [(236, "3.5"), (236, "2"), ((.inserted 236 1), "1"), (1, "2")],
     [(16, "1")],
     [(15, "1"), ((.inserted 236 1), "1")],
     [(236, "3"), (236, "3.1"), (236, "3.2"), (236, "3.3"), (236, "3.4"), (236, "3.5"), (236, "3.6")],
     [(237, "3"), (237, "3.1"), (237, "3.2"), (237, "3.3"), (237, "3.4")],
     [(9, "2"), (5, "1"), (6, "1"), (9, "1"), (10, "1")],
     [((.inserted 236 1), "2"), (236, "1"), (236, "2"), (236, "3"), ((.inserted 236 1), "1"), (1, "1"), (2, "1"), (3, "1"), (4, "1"), (5, "1"), (6, "1")],
     [(237, "3"), (237, "1"), (237, "2"), (7, "1"), (8, "1"), (9, "1"), (9, "2"), (10, "1")],
     [(14, "2"), (11, "1"), (12, "1"), (12, "2"), (13, "1"), (14, "1")],
     [(239, "1"), (238, "1"), (238, "3"), (239, "3")],
     [(.body, "2")],
     [(238, "2"), (238, "1"), (239, "1"), (241, "4"), (.body, "2")],
     [(238, "2"), (238, "1"), (238, "3"), (238, "4"), (234, "2"), (232, "1")],
     [(239, "2"), (239, "1"), (239, "3"), (238, "3"), (9, "1"), (.body, "2")],
     [(10, "1")],
     [(9, "1")],
     [(9, "1"), (240, "1.6")],
     [(240, "2")],
     [(240, "1"), (240, "1.1"), (240, "1.2"), (240, "1.3"), (240, "1.4"), (240, "1.5"), (240, "1.6"), (240, "1.7"), (240, "1.8")],
     [(241, "6"), (241, "1")],
     [(7, "1"), (2, "1"), (3, "2"), (5, "1"), (6, "1")],
     [(3, "1"), (2, "1"), (3, "2"), (240, "2")],
     [(240, "1"), (240, "2"), (240, "1.2"), (240, "1.6"), (1, "1"), (9, "1")],
     [(241, "6"), (241, "1"), (241, "2"), (241, "3"), (241, "4"), (241, "5"), (4, "1"), (5, "1"), (6, "1"), (7, "1"), (8, "1")],
     [(242, "2"), (242, "1")]] := rfl

/-- 最高法指导性案例第93号（于欢故意伤害防卫过当案）× 最高检指导性案例第47号（昆山于海明特殊防卫案）校准验证：
验证防卫过当双合取要件触发法定必减免处罚，单缺一要件仍免责，以及针对正在进行行凶暴力犯罪适用第20条第3款特殊防卫无条件免责。 -/
private theorem guidingCase93_and_sppGuidingCase47_selfDefense_calibration :
    let gc093YuHuan : Art20DefenseFacts :=
      { protectedDomain := some .otherPersonRights,
        unlawfulInfringementOngoing := .established,
        defensiveIntent := .established,
        directedAtAssailant := .established,
        isSpecialViolentCrime := .negated,
        specialViolentCrimeKind := none,
        exceedsNecessaryLimitClearly := .established,
        causesMajorHarm := .established,
        causedAssailantInjuryOrDeath := .established }
    let sppGc047Kunshan : Art20DefenseFacts :=
      { protectedDomain := some .selfRights,
        unlawfulInfringementOngoing := .established,
        defensiveIntent := .established,
        directedAtAssailant := .established,
        isSpecialViolentCrime := .established,
        specialViolentCrimeKind := some .violentAssault,
        exceedsNecessaryLimitClearly := .established,
        causesMajorHarm := .established,
        causedAssailantInjuryOrDeath := .established }
    evaluateArt20SelfDefense.expected gc093YuHuan =
      some ⟨.excessiveDefenseMandatoryMitigationOrExemption, .negated, true⟩ ∧
    evaluateArt20SelfDefense.expected
      { gc093YuHuan with exceedsNecessaryLimitClearly := .negated } =
      some ⟨.ordinaryJustifiableDefenseExempt, .established, false⟩ ∧
    evaluateArt20SelfDefense.expected sppGc047Kunshan =
      some ⟨.specialDefenseExempt, .established, false⟩ := by
  decide

end CnLaw.Semantics.Criminal.GeneralProvisions.PersonalRightsAndSelfDefense
