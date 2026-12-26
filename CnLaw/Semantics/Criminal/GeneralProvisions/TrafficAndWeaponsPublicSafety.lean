import CnLaw.Kernel.LegalModel.Attributes
import CnLaw.Kernel.Organization

/-!
# 《中华人民共和国刑法》危害公共安全之危险方法、交通肇事、妨害安全驾驶与枪支弹药爆炸物犯罪

版本与覆盖范围：
1. **《中华人民共和国刑法》**（`cn_08_001`，版别 `"2024-03-01"`）：
   - **第99条**（“以上、以下、以内，包括本数”法定闭区间边界规则）；
   - **第114条、第115条第1款与第2款**（放火、决水、爆炸、投放危险物质及以危险方法危害公共安全罪的具体危险犯
     `36–120` 个月、故意实害犯 `≥ 120` 个月/无期/死刑，以及过失犯 `36–84` 个月与“情节较轻” `0–36` 个月双档，
     并与第133条交通肇事罪形成主观罪过与刑档上限精确对照）；
   - **第133条、第232条、第234条** × **《最高人民法院关于审理交通肇事刑事案件具体应用法律若干问题的解释》**
     （`法释〔2000〕33号`，版别 `"2000-11-21"`，第1条至第9条）：事故责任×伤亡与无能力赔偿直接财产损失（以整数“分”计，
     `30万元 = 30_000_000分`、`60万元 = 60_000_000分`，及第9条省级高院备案幅度 `30万–60万`、`60万–100万`）三档梯度、
     第2条第2款第（六）项逃离现场入罪与第3条“交通运输肇事后逃逸”升档的**禁止重复评价**边界、第5条第1款“因逃逸致人死亡”
     （`84–180` 个月）救助因果要件（区别于当场死亡后逃逸留守第二档 `36–84` 个月）、第5条第2款四类主体指使逃逸共犯与
     第7条三类主体指使强令违章驾驶入罪的主体非对称边界、第6条带离现场隐藏遗弃致死/严重残疾向第232条故意杀人罪与
     第234条第2款故意伤害罪转化，以及第8条公共交通管理范围内外分流；
   - **第133条之二**（《刑法修正案（十一）》增设妨害安全驾驶罪）：行驶中的公共交通工具上乘客对驾驶人员使用暴力或
     抢控驾驶操纵装置（第1款）与驾驶人员擅离职守互殴或殴打他人（第2款）的双主体入罪要件（`0–12` 个月 + 并处或单处罚金），
     以及第3款同时构成其他犯罪（如第114条、第115条、第234条）时的择一重罪处断规则；
   - **第125条第1款与第3款、第127条第1款与第2款、第128条第1款** ×
     **《最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释》**
     （`法释〔2001〕15号`，2009年修正版别 `"2009-11-16"`，第1、2、4、5、7、8、9条）×
     **《最高人民法院、最高人民检察院关于涉以压缩气体为动力的枪支、气枪铅弹刑事案件定罪量刑问题的批复》**
     （`法释〔2018〕8号`，版别 `"2018-03-30"`，第一项、第二项）：成套与非成套枪支散件 `30 : 1` 折算、多类型枪支弹药与
     爆炸物无截断整数加权折算、第125条五倍升档（手榴弹 `1 -> 3` 枚特则）、单位双罚、介绍买卖共犯、第9条正常生产生活用
     爆炸物从宽及人员集中区域/三年两次行政处罚排除、第127条盗窃抢夺与抢劫/国家机关军警民兵枪支弹药爆炸物单支军用枪三阶严格递进、
     第8条“非法储存”与“非法持有”“私藏”界分、第128条弹药二倍入罪与枪支 `2/5` 支升档非对称，以及`法释〔2018〕8号`对低比动能
     压缩气体枪支和气枪铅弹“不能唯数量论”的三值综合社会危害性实质校准与唯数量机械适用的精确分歧。

模型边界：所有金额均以整数“分”（`1 元 = 100 分`）精确表示，自由刑区间均以整月（`1 年 = 12 个月`）表示；待核定证据与
实质危害性综合评估保留 `FactStatus` 三值状态（`.established` / `.negated` / `.undetermined`），不作静默布尔坍缩。
-/

namespace CnLaw.Semantics.Criminal.GeneralProvisions.TrafficAndWeaponsPublicSafety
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

@[legal_auxiliary "三值列表全称确证充要引理"]
private theorem all_established_iff : ∀ (xs : List FactStatus),
    FactStatus.all xs = .established ↔ ∀ x ∈ xs, x = .established
  | [] => by simp [FactStatus.all]
  | x :: xs => by
    simp only [FactStatus.all, and_established_iff, List.mem_cons, forall_eq_or_imp]
    rw [all_established_iff xs]

/-! ## 一、法定主刑梯度、附加罚金模式与第99条“以上、以下、以内包括本数”闭区间体系 -/

/-- 本模块涵盖的七档分则自由刑法定幅度。 -/
@[legal_model, legal_non_action] inductive PublicSafetyCustodialTier where
  | upToOneYearDetentionOrSurveillance
  | upToThreeYearsDetentionOrSurveillance
  | upToThreeYearsOrDetention
  | threeToSevenYearsFixedTerm
  | threeToTenYearsFixedTerm
  | sevenToFifteenYearsFixedTerm
  | tenYearsOrMoreLifeOrDeath
  deriving DecidableEq, Repr

@[legal_model] def publicSafetyCustodialTiers :
    LegalModel (List PublicSafetyCustodialTier) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 133 "1"
        "违反交通运输管理法规，因而发生重大事故，致人重伤、死亡或者使公私财产遭受重大损失的，处三年以下有期徒刑或者拘役；交通运输肇事后逃逸或者有其他特别恶劣情节的，处三年以上七年以下有期徒刑；因逃逸致人死亡的，处七年以上有期徒刑。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 133 2) "1"
          "对行驶中的公共交通工具的驾驶人员使用暴力或者抢控驾驶操纵装置，干扰公共交通工具正常行驶，危及公共安全的，处一年以下有期徒刑、拘役或者管制，并处或者单处罚金。",
        .relatedProvision, "第133条之二第1款配置一年以下有期徒刑、拘役或者管制。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 128 "1"
          "违反枪支管理规定，非法持有、私藏枪支、弹药的，处三年以下有期徒刑、拘役或者管制；情节严重的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "第128条第1款基础档为三年以下有期徒刑、拘役或者管制。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 114 "1"
          "放火、决水、爆炸以及投放毒害性、放射性、传染病病原体等物质或者以其他危险方法危害公共安全，尚未造成严重后果的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "第114条配置三年以上十年以下有期徒刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 115 "1"
          "放火、决水、爆炸以及投放毒害性、放射性、传染病病原体等物质或者以其他危险方法致人重伤、死亡或者使公私财产遭受重大损失的，处十年以上有期徒刑、无期徒刑或者死刑。",
        .relatedProvision, "第115条第1款配置十年以上有期徒刑、无期徒刑或者死刑。"⟩]
     methods := [.literal, .systematic]
     conclusion := "危害公共安全之危险方法、交通肇事、妨害安全驾驶、枪支弹药爆炸物及关联故意杀人、故意伤害条款共涉及七档分则自由刑幅度。"
     scopeNote := "第133条“处七年以上有期徒刑”受刑法总则第45条单罪有期徒刑十五年（180个月）上限约束；其余管制、拘役与有期徒刑下限另依总则核定。" },
   [.upToOneYearDetentionOrSurveillance,
    .upToThreeYearsDetentionOrSurveillance,
    .upToThreeYearsOrDetention,
    .threeToSevenYearsFixedTerm,
    .threeToTenYearsFixedTerm,
    .sevenToFifteenYearsFixedTerm,
    .tenYearsOrMoreLifeOrDeath]⟩

@[legal_model] def publicSafetyCustodialTierTerms :
    LegalModel.EnumerationMapping publicSafetyCustodialTiers :=
  { entries := [
      ("处一年以下有期徒刑", [.upToOneYearDetentionOrSurveillance]),
      ("拘役或者管制；", [.upToThreeYearsDetentionOrSurveillance]),
      ("三年以下有期徒刑或者拘役", [.upToThreeYearsOrDetention]),
      ("三年以上七年以下有期徒刑", [.threeToSevenYearsFixedTerm]),
      ("三年以上十年以下有期徒刑", [.threeToTenYearsFixedTerm]),
      ("处七年以上有期徒刑", [.sevenToFifteenYearsFixedTerm]),
      ("十年以上有期徒刑、无期徒刑", [.tenYearsOrMoreLifeOrDeath])] }

/-- 本模块涵盖的三类罚金刑配置模式：不设罚金刑、对自然人并处或单处罚金（第133条之二）、单位双罚中对单位判处罚金（第125条第3款）。 -/
@[legal_model, legal_non_action] inductive PublicSafetyFineMode where
  | noFine
  | concurrentOrStandaloneFine
  | unitDualFine
  deriving DecidableEq, Repr

@[legal_model] def publicSafetyFineModes :
    LegalModel (List PublicSafetyFineMode) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 133 2) "1"
        "对行驶中的公共交通工具的驾驶人员使用暴力或者抢控驾驶操纵装置，干扰公共交通工具正常行驶，危及公共安全的，处一年以下有期徒刑、拘役或者管制，并处或者单处罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 114 "1"
          "放火、决水、爆炸以及投放毒害性、放射性、传染病病原体等物质或者以其他危险方法危害公共安全，尚未造成严重后果的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "第114条、第115条、第125条第1款、第127条、第128条第1款、第133条、第232条、第234条对自然人均未配置分则罚金刑。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 125 "3"
          "单位犯前两款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照第一款的规定处罚。",
        .relatedProvision, "第125条第3款单位犯罪实行对单位判处罚金并依第1款追究责任人员的双罚制。"⟩]
     methods := [.literal, .systematic]
     conclusion := "本模块所涉罪名除第133条之二对自然人配置并处或者单处罚金、第125条第3款对单位判处罚金外，其余自然人罪刑条文均不设罚金刑。"
     scopeNote := "无期徒刑或死刑涉及没收财产等总则附加刑规则的，另依刑法总则核定。" },
   [.noFine, .concurrentOrStandaloneFine, .unitDualFine]⟩

@[legal_model] def publicSafetyFineModeTerms :
    LegalModel.EnumerationMapping publicSafetyFineModes :=
  { entries := [
      ("尚未造成严重后果的", [.noFine]),
      ("并处或者单处罚金", [.concurrentOrStandaloneFine]),
      ("对单位判处罚金", [.unitDualFine])] }

/-- 依第99条“以上、以下、以内，包括本数”确定的七档自由刑整月数上下限 `(下限整月, Option 上限整月)`；
`none` 表示定期刑之上允许适用无期徒刑或者死刑。 -/
@[legal_model] def publicSafetyMonthBounds :
    LegalModel (PublicSafetyCustodialTier → Nat × Option Nat) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
        "本法所称以上、以下、以内，包括本数。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 133 2) "1"
          "对行驶中的公共交通工具的驾驶人员使用暴力或者抢控驾驶操纵装置，干扰公共交通工具正常行驶，危及公共安全的，处一年以下有期徒刑、拘役或者管制，并处或者单处罚金。",
        .relatedProvision, "一年以下对应 0..12 个整月闭区间。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 128 "1"
          "违反枪支管理规定，非法持有、私藏枪支、弹药的，处三年以下有期徒刑、拘役或者管制；情节严重的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "三年以下对应 0..36 个整月，三年以上七年以下对应 36..84 个整月。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 133 "1"
          "违反交通运输管理法规，因而发生重大事故，致人重伤、死亡或者使公私财产遭受重大损失的，处三年以下有期徒刑或者拘役；交通运输肇事后逃逸或者有其他特别恶劣情节的，处三年以上七年以下有期徒刑；因逃逸致人死亡的，处七年以上有期徒刑。",
        .relatedProvision, "七年以上有期徒刑单罪上限为十五年，对应 84..180 个整月闭区间。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 114 "1"
          "放火、决水、爆炸以及投放毒害性、放射性、传染病病原体等物质或者以其他危险方法危害公共安全，尚未造成严重后果的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "三年以上十年以下对应 36..120 个整月闭区间。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 115 "1"
          "放火、决水、爆炸以及投放毒害性、放射性、传染病病原体等物质或者以其他危险方法致人重伤、死亡或者使公私财产遭受重大损失的，处十年以上有期徒刑、无期徒刑或者死刑。",
        .relatedProvision, "十年以上有期徒刑、无期徒刑或者死刑定期刑下限为 120 个整月，无定期上限。"⟩]
     methods := [.literal, .systematic]
     conclusion := "按 1 年 = 12 个月及第99条含本数规则，七档自由刑整月幅度分别为 0..12、0..36、0..36、36..84、36..120、84..180 及 120 以上（可至无期或死刑）。"
     scopeNote := "分则未载明起刑年数的档位下限记为 0，具体拘役（1..6个月）、管制（3..24个月）与有期徒刑（6..180个月）刑种折抵另依总则。" },
   fun
   | .upToOneYearDetentionOrSurveillance => (0, some 12)
   | .upToThreeYearsDetentionOrSurveillance => (0, some 36)
   | .upToThreeYearsOrDetention => (0, some 36)
   | .threeToSevenYearsFixedTerm => (36, some 84)
   | .threeToTenYearsFixedTerm => (36, some 120)
   | .sevenToFifteenYearsFixedTerm => (84, some 180)
   | .tenYearsOrMoreLifeOrDeath => (120, none)⟩

/-- 依第99条“以上、以下、以内，包括本数”核验定期自由刑整月数是否落入给定分则档位闭区间。 -/
@[legal_model] def publicSafetyMonthsWithinTier :
    LegalModel (PublicSafetyCustodialTier → Nat → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
        "本法所称以上、以下、以内，包括本数。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 133 "1"
          "违反交通运输管理法规，因而发生重大事故，致人重伤、死亡或者使公私财产遭受重大损失的，处三年以下有期徒刑或者拘役；交通运输肇事后逃逸或者有其他特别恶劣情节的，处三年以上七年以下有期徒刑；因逃逸致人死亡的，处七年以上有期徒刑。",
        .relatedProvision, "各档“以下”“以上”端点整月数均包含在对应法定刑幅度内。"⟩]
     methods := [.literal, .systematic]
     conclusion := "定期刑整月数须不低于档位下限，且在设有定期刑上限时不超过该上限（两端点均含本数）。"
     scopeNote := "无期徒刑与死刑适用资格由专门谓词核验。" },
   fun tier months =>
     let (lo, hi?) := publicSafetyMonthBounds.expected tier
     match hi? with
     | some hi => decide (lo ≤ months ∧ months ≤ hi)
     | none => decide (lo ≤ months)⟩

/-- 判断分则自由刑档位是否允许判处无期徒刑或者死刑。 -/
@[legal_model] def publicSafetyAllowsLifeOrDeath :
    LegalModel (PublicSafetyCustodialTier → Bool) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 115 "1"
        "放火、决水、爆炸以及投放毒害性、放射性、传染病病原体等物质或者以其他危险方法致人重伤、死亡或者使公私财产遭受重大损失的，处十年以上有期徒刑、无期徒刑或者死刑。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 133 "1"
          "违反交通运输管理法规，因而发生重大事故，致人重伤、死亡或者使公私财产遭受重大损失的，处三年以下有期徒刑或者拘役；交通运输肇事后逃逸或者有其他特别恶劣情节的，处三年以上七年以下有期徒刑；因逃逸致人死亡的，处七年以上有期徒刑。",
        .relatedProvision, "第133条最高档“处七年以上有期徒刑”仅限有期徒刑，不含无期徒刑或者死刑。"⟩]
     methods := [.literal, .systematic]
     conclusion := "七档主刑中唯有“十年以上有期徒刑、无期徒刑或者死刑”档位允许适用无期徒刑或者死刑；第133条第三档“七年以上有期徒刑”不允许适用无期徒刑或死刑。"
     scopeNote := "死刑适用对象与核准程序另受刑法总则第48条、第49条约束。" },
   fun
   | .upToOneYearDetentionOrSurveillance => false
   | .upToThreeYearsDetentionOrSurveillance => false
   | .upToThreeYearsOrDetention => false
   | .threeToSevenYearsFixedTerm => false
   | .threeToTenYearsFixedTerm => false
   | .sevenToFifteenYearsFixedTerm => false
   | .tenYearsOrMoreLifeOrDeath => true⟩

/-- 统一法定刑幅度载体：分则自由刑档位与附加罚金模式。 -/
@[legal_model] structure PublicSafetySentenceBand where
  custodial : PublicSafetyCustodialTier
  fineMode : PublicSafetyFineMode
  deriving DecidableEq, Repr

/-- 用于跨罪名法定刑轻重比较的上限序值（无期/死刑档位记为 `1000` 个月之上，严格重于一切有期徒刑上限 `≤ 180`）。 -/
@[legal_model] def custodialCeilingOrder (hi? : Option Nat) : Nat :=
  match hi? with
  | some hi => hi
  | none => 1000

/-- 罚金配置轻重序值：不设罚金 `0` < 并处或单处罚金/单位双罚 `1`。 -/
@[legal_model] def fineModeWeight : PublicSafetyFineMode → Nat
  | .noFine => 0
  | .concurrentOrStandaloneFine => 1
  | .unitDualFine => 1

theorem art99InclusiveBounds_and_custodial_edges :
    publicSafetyMonthBounds.expected .upToOneYearDetentionOrSurveillance = (0, some 12) ∧
    publicSafetyMonthBounds.expected .upToThreeYearsDetentionOrSurveillance = (0, some 36) ∧
    publicSafetyMonthBounds.expected .upToThreeYearsOrDetention = (0, some 36) ∧
    publicSafetyMonthBounds.expected .threeToSevenYearsFixedTerm = (36, some 84) ∧
    publicSafetyMonthBounds.expected .threeToTenYearsFixedTerm = (36, some 120) ∧
    publicSafetyMonthBounds.expected .sevenToFifteenYearsFixedTerm = (84, some 180) ∧
    publicSafetyMonthBounds.expected .tenYearsOrMoreLifeOrDeath = (120, none) ∧
    publicSafetyMonthsWithinTier.expected .upToOneYearDetentionOrSurveillance 0 = true ∧
    publicSafetyMonthsWithinTier.expected .upToOneYearDetentionOrSurveillance 12 = true ∧
    publicSafetyMonthsWithinTier.expected .upToOneYearDetentionOrSurveillance 13 = false ∧
    publicSafetyMonthsWithinTier.expected .upToThreeYearsDetentionOrSurveillance 36 = true ∧
    publicSafetyMonthsWithinTier.expected .upToThreeYearsDetentionOrSurveillance 37 = false ∧
    publicSafetyMonthsWithinTier.expected .upToThreeYearsOrDetention 36 = true ∧
    publicSafetyMonthsWithinTier.expected .upToThreeYearsOrDetention 37 = false ∧
    publicSafetyMonthsWithinTier.expected .threeToSevenYearsFixedTerm 35 = false ∧
    publicSafetyMonthsWithinTier.expected .threeToSevenYearsFixedTerm 36 = true ∧
    publicSafetyMonthsWithinTier.expected .threeToSevenYearsFixedTerm 84 = true ∧
    publicSafetyMonthsWithinTier.expected .threeToSevenYearsFixedTerm 85 = false ∧
    publicSafetyMonthsWithinTier.expected .threeToTenYearsFixedTerm 35 = false ∧
    publicSafetyMonthsWithinTier.expected .threeToTenYearsFixedTerm 36 = true ∧
    publicSafetyMonthsWithinTier.expected .threeToTenYearsFixedTerm 120 = true ∧
    publicSafetyMonthsWithinTier.expected .threeToTenYearsFixedTerm 121 = false ∧
    publicSafetyMonthsWithinTier.expected .sevenToFifteenYearsFixedTerm 83 = false ∧
    publicSafetyMonthsWithinTier.expected .sevenToFifteenYearsFixedTerm 84 = true ∧
    publicSafetyMonthsWithinTier.expected .sevenToFifteenYearsFixedTerm 180 = true ∧
    publicSafetyMonthsWithinTier.expected .sevenToFifteenYearsFixedTerm 181 = false ∧
    publicSafetyMonthsWithinTier.expected .tenYearsOrMoreLifeOrDeath 119 = false ∧
    publicSafetyMonthsWithinTier.expected .tenYearsOrMoreLifeOrDeath 120 = true ∧
    publicSafetyMonthsWithinTier.expected .tenYearsOrMoreLifeOrDeath 240 = true ∧
    publicSafetyAllowsLifeOrDeath.expected .upToOneYearDetentionOrSurveillance = false ∧
    publicSafetyAllowsLifeOrDeath.expected .upToThreeYearsDetentionOrSurveillance = false ∧
    publicSafetyAllowsLifeOrDeath.expected .upToThreeYearsOrDetention = false ∧
    publicSafetyAllowsLifeOrDeath.expected .threeToSevenYearsFixedTerm = false ∧
    publicSafetyAllowsLifeOrDeath.expected .threeToTenYearsFixedTerm = false ∧
    publicSafetyAllowsLifeOrDeath.expected .sevenToFifteenYearsFixedTerm = false ∧
    publicSafetyAllowsLifeOrDeath.expected .tenYearsOrMoreLifeOrDeath = true := by
  decide

theorem publicSafetyMonthsWithinTier_iff (tier : PublicSafetyCustodialTier) (months : Nat) :
    publicSafetyMonthsWithinTier.expected tier months = true ↔
      (publicSafetyMonthBounds.expected tier).1 ≤ months ∧
      match (publicSafetyMonthBounds.expected tier).2 with
      | some hi => months ≤ hi
      | none => True := by
  cases tier <;>
    dsimp only [publicSafetyMonthsWithinTier, publicSafetyMonthBounds] <;>
    simp

/-! ## 二、第114条与第115条：危险方法危害公共安全具体危险犯、故意实害犯与过失双档阶梯 -/

/-- 第114条与第115条第1款并列规定的五类危害公共安全行为方式。 -/
@[legal_model, legal_non_action] inductive DangerousMethodModality where
  | arson
  | breachingDikes
  | explosion
  | releasingHazardousSubstance
  | otherDangerousMethod
  deriving DecidableEq, Repr

@[legal_model] def dangerousMethodModalities :
    LegalModel (List DangerousMethodModality) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 114 "1"
        "放火、决水、爆炸以及投放毒害性、放射性、传染病病原体等物质或者以其他危险方法危害公共安全，尚未造成严重后果的，处三年以上十年以下有期徒刑。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 115 "1"
          "放火、决水、爆炸以及投放毒害性、放射性、传染病病原体等物质或者以其他危险方法致人重伤、死亡或者使公私财产遭受重大损失的，处十年以上有期徒刑、无期徒刑或者死刑。",
        .relatedProvision, "第115条第1款沿用同一组五类危害公共安全行为方式。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第114条与第115条共同规制放火、决水、爆炸、投放毒害性/放射性/传染病病原体等危险物质及以其他危险方法危害公共安全五类行为。"
     scopeNote := "“以其他危险方法”在体系解释上须与放火、决水、爆炸、投放危险物质具有相当的公共安全危险性。" },
   [.arson, .breachingDikes, .explosion, .releasingHazardousSubstance, .otherDangerousMethod]⟩

@[legal_model] def dangerousMethodModalityTerms :
    LegalModel.EnumerationMapping dangerousMethodModalities :=
  { entries := [
      ("放火", [.arson]),
      ("决水", [.breachingDikes]),
      ("爆炸", [.explosion]),
      ("投放毒害性", [.releasingHazardousSubstance]),
      ("以其他危险方法", [.otherDangerousMethod])] }

/-- 第114条、第115条第1款与第115条第2款的主观罪过形态：故意与过失。 -/
@[legal_model, legal_non_action] inductive PublicSafetyMentalState where
  | intentional
  | negligent
  deriving DecidableEq, Repr

@[legal_model] def publicSafetyMentalStates :
    LegalModel (List PublicSafetyMentalState) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 115 "2"
        "过失犯前款罪的，处三年以上七年以下有期徒刑；情节较轻的，处三年以下有期徒刑或者拘役。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 114 "1"
          "放火、决水、爆炸以及投放毒害性、放射性、传染病病原体等物质或者以其他危险方法危害公共安全，尚未造成严重后果的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "第114条具体危险犯及第115条第1款实害犯以故意为主观要件。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第114条与第115条第1款规制故意危害公共安全犯罪；第115条第2款专门规制过失致人重伤、死亡或使公私财产遭受重大损失。"
     scopeNote := "过失仅在造成第115条第1款实害结果时入罪，不存在尚未造成严重后果的过失危险犯。" },
   [.intentional, .negligent]⟩

@[legal_model] def publicSafetyMentalStateTerms :
    LegalModel.EnumerationMapping publicSafetyMentalStates :=
  { entries := [
      ("危害公共安全", [.intentional]),
      ("过失犯前款罪", [.negligent])] }

/-- 第114条与第115条四类定罪量刑档位归属。 -/
@[legal_model, legal_non_action] inductive DangerousMethodTierOutcome where
  | art114ConcreteEndangerment
  | art115Para1IntentionalResult
  | art115Para2NegligentStandard
  | art115Para2NegligentMinor
  deriving DecidableEq, Repr

@[legal_model] def dangerousMethodTierOutcomes :
    LegalModel (List DangerousMethodTierOutcome) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 115 "1"
        "放火、决水、爆炸以及投放毒害性、放射性、传染病病原体等物质或者以其他危险方法致人重伤、死亡或者使公私财产遭受重大损失的，处十年以上有期徒刑、无期徒刑或者死刑。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 114 "1"
          "放火、决水、爆炸以及投放毒害性、放射性、传染病病原体等物质或者以其他危险方法危害公共安全，尚未造成严重后果的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "第114条故意具体危险犯尚未造成严重后果档。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 115 "2"
          "过失犯前款罪的，处三年以上七年以下有期徒刑；情节较轻的，处三年以下有期徒刑或者拘役。",
        .relatedProvision, "第115条第2款过失基本档与情节较轻档。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第114条与第115条形成故意尚未造成严重后果（3..10年）、故意致重伤死亡或重大财产损失（10年以上/无期/死刑）、过失标准档（3..7年）与过失情节较轻档（3年以下或拘役）四级结构。"
     scopeNote := "四档均不并处罚金刑。" },
   [.art114ConcreteEndangerment,
    .art115Para1IntentionalResult,
    .art115Para2NegligentStandard,
    .art115Para2NegligentMinor]⟩

@[legal_model] def dangerousMethodTierOutcomeTerms :
    LegalModel.EnumerationMapping dangerousMethodTierOutcomes :=
  { entries := [
      ("尚未造成严重后果的", [.art114ConcreteEndangerment]),
      ("致人重伤、死亡", [.art115Para1IntentionalResult]),
      ("过失犯前款罪的", [.art115Para2NegligentStandard]),
      ("情节较轻的", [.art115Para2NegligentMinor])] }

/-- 第114条与第115条案件事实结构。 -/
@[legal_model] structure DangerousMethodFacts where
  modality : DangerousMethodModality
  mentalState : PublicSafetyMentalState
  actCommitted : FactStatus
  endangeredPublicSafety : FactStatus
  causedSeriousInjuryOrDeath : FactStatus
  causedMajorPropertyLoss : FactStatus
  minorCircumstancesForNegligence : FactStatus

/-- 第114条与第115条第1款、第2款联合定罪量刑模型：返回 `(是否构成犯罪, Option (定罪档位 × 法定刑幅度))`。 -/
@[legal_model] def evaluateArt114And115 :
    LegalModel (DangerousMethodFacts → FactStatus × Option (DangerousMethodTierOutcome × PublicSafetySentenceBand)) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 114 "1"
        "放火、决水、爆炸以及投放毒害性、放射性、传染病病原体等物质或者以其他危险方法危害公共安全，尚未造成严重后果的，处三年以上十年以下有期徒刑。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 115 "1"
          "放火、决水、爆炸以及投放毒害性、放射性、传染病病原体等物质或者以其他危险方法致人重伤、死亡或者使公私财产遭受重大损失的，处十年以上有期徒刑、无期徒刑或者死刑。",
        .relatedProvision, "故意实施危险方法致人重伤、死亡或者使公私财产遭受重大损失的，升入第115条第1款。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 115 "2"
          "过失犯前款罪的，处三年以上七年以下有期徒刑；情节较轻的，处三年以下有期徒刑或者拘役。",
        .relatedProvision, "过失实施前款行为须造成实害结果方构成犯罪，并按情节较轻与否分处 0..36 个月或 36..84 个月。"⟩]
     methods := [.literal, .systematic]
     conclusion := "故意行为满足危害公共安全即入罪（未致实害处 36..120 个月，致重伤死亡或重大财产损失处 120 个月以上/无期/死刑）；过失行为须造成重伤死亡或重大财产损失方入罪，并按情节较轻与否分处 0..36 个月或 36..84 个月。"
     scopeNote := "故意实害犯不适用第115条第2款的“情节较轻”降档；实害结果或情节较轻待核定时保留犯罪成立状态而将具体刑档置为 `none`。"
     externalFacts := ["危害公共安全行为方式、故意或过失心理状态、具体公共安全危险、重伤死亡或重大公私财产损失结果及过失情节较轻认定。"] },
   fun f =>
     let baseAct := f.actCommitted.and f.endangeredPublicSafety
     let seriousResult := f.causedSeriousInjuryOrDeath.or f.causedMajorPropertyLoss
     match f.mentalState with
     | .intentional =>
       match baseAct with
       | .established =>
         match seriousResult with
         | .established =>
           (.established,
            some (.art115Para1IntentionalResult, ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩))
         | .negated =>
           (.established,
            some (.art114ConcreteEndangerment, ⟨.threeToTenYearsFixedTerm, .noFine⟩))
         | .undetermined => (.established, none)
       | .negated => (.negated, none)
       | .undetermined => (.undetermined, none)
     | .negligent =>
       let negCrime := baseAct.and seriousResult
       match negCrime with
       | .established =>
         match f.minorCircumstancesForNegligence with
         | .established =>
           (.established,
            some (.art115Para2NegligentMinor, ⟨.upToThreeYearsOrDetention, .noFine⟩))
         | .negated =>
           (.established,
            some (.art115Para2NegligentStandard, ⟨.threeToSevenYearsFixedTerm, .noFine⟩))
         | .undetermined => (.established, none)
       | .negated => (.negated, none)
       | .undetermined => (.undetermined, none)⟩

theorem art114ConcreteEndangerment_iff_and_negligence_nonCrime (f : DangerousMethodFacts) :
    ((evaluateArt114And115.expected f =
        (.established,
         some (.art114ConcreteEndangerment, ⟨.threeToTenYearsFixedTerm, .noFine⟩))) ↔
      (f.mentalState = .intentional ∧
       f.actCommitted = .established ∧
       f.endangeredPublicSafety = .established ∧
       f.causedSeriousInjuryOrDeath = .negated ∧
       f.causedMajorPropertyLoss = .negated)) ∧
    (f.mentalState = .negligent →
     f.causedSeriousInjuryOrDeath = .negated →
     f.causedMajorPropertyLoss = .negated →
     evaluateArt114And115.expected f = (.negated, none)) := by
  rcases f with ⟨mod, ms, act, endang, inj, prop, minor⟩
  dsimp only [evaluateArt114And115]
  cases ms <;> cases act <;> cases endang <;> cases inj <;> cases prop <;> cases minor <;>
    simp [FactStatus.and, FactStatus.or]

theorem art115Para1IntentionalEscalation_iff_and_minorIrrelevance (f : DangerousMethodFacts) :
    ((evaluateArt114And115.expected f =
        (.established,
         some (.art115Para1IntentionalResult, ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩))) ↔
      (f.mentalState = .intentional ∧
       f.actCommitted = .established ∧
       f.endangeredPublicSafety = .established ∧
       (f.causedSeriousInjuryOrDeath = .established ∨
        f.causedMajorPropertyLoss = .established))) ∧
    (f.mentalState = .intentional →
     ∀ m1 m2 : FactStatus,
       evaluateArt114And115.expected { f with minorCircumstancesForNegligence := m1 } =
         evaluateArt114And115.expected { f with minorCircumstancesForNegligence := m2 }) := by
  constructor
  · rcases f with ⟨mod, ms, act, endang, inj, prop, minor⟩
    dsimp only [evaluateArt114And115]
    cases ms <;> cases act <;> cases endang <;> cases inj <;> cases prop <;> cases minor <;>
      simp [FactStatus.and, FactStatus.or]
  · intro hInt m1 m2
    rcases f with ⟨mod, ms, act, endang, inj, prop, minor⟩
    subst hInt
    rfl

theorem art115Para2NegligentLadder_iff_and_intentional_custodial_gap (f : DangerousMethodFacts) :
    ((evaluateArt114And115.expected f =
        (.established,
         some (.art115Para2NegligentStandard, ⟨.threeToSevenYearsFixedTerm, .noFine⟩))) ↔
      (f.mentalState = .negligent ∧
       f.actCommitted = .established ∧
       f.endangeredPublicSafety = .established ∧
       (f.causedSeriousInjuryOrDeath = .established ∨
        f.causedMajorPropertyLoss = .established) ∧
       f.minorCircumstancesForNegligence = .negated)) ∧
    ((evaluateArt114And115.expected f =
        (.established,
         some (.art115Para2NegligentMinor, ⟨.upToThreeYearsOrDetention, .noFine⟩))) ↔
      (f.mentalState = .negligent ∧
       f.actCommitted = .established ∧
       f.endangeredPublicSafety = .established ∧
       (f.causedSeriousInjuryOrDeath = .established ∨
        f.causedMajorPropertyLoss = .established) ∧
       f.minorCircumstancesForNegligence = .established)) ∧
    -- 过失最高刑上限（84个月）与故意实害犯最低起刑（120个月）之间存在严格 36 个月无重叠断层，且过失犯绝不适用无期徒刑或死刑
    (publicSafetyMonthBounds.expected .threeToSevenYearsFixedTerm).2 = some 84 ∧
    (publicSafetyMonthBounds.expected .tenYearsOrMoreLifeOrDeath).1 = 120 ∧
    84 + 36 = 120 ∧
    publicSafetyAllowsLifeOrDeath.expected .threeToSevenYearsFixedTerm = false ∧
    publicSafetyAllowsLifeOrDeath.expected .upToThreeYearsOrDetention = false ∧
    publicSafetyAllowsLifeOrDeath.expected .tenYearsOrMoreLifeOrDeath = true := by
  refine ⟨?_, ?_, rfl, rfl, rfl, rfl, rfl, rfl⟩
  · rcases f with ⟨mod, ms, act, endang, inj, prop, minor⟩
    dsimp only [evaluateArt114And115]
    cases ms <;> cases act <;> cases endang <;> cases inj <;> cases prop <;> cases minor <;>
      simp [FactStatus.and, FactStatus.or]
  · rcases f with ⟨mod, ms, act, endang, inj, prop, minor⟩
    dsimp only [evaluateArt114And115]
    cases ms <;> cases act <;> cases endang <;> cases inj <;> cases prop <;> cases minor <;>
      simp [FactStatus.and, FactStatus.or]

/-! ## 三、第133条交通肇事罪 ×《法释〔2000〕33号》第1至9条及第232条、第234条转化边界 -/

/-- 《法释〔2000〕33号》第1条、第2条、第4条界分的四档交通事故责任等级。 -/
@[legal_model, legal_non_action] inductive TrafficResponsibilityLevel where
  | fullResponsibility
  | primaryResponsibility
  | equalResponsibility
  | secondaryOrNoResponsibility
  deriving DecidableEq, Repr

@[legal_model] def trafficResponsibilityLevels :
    LegalModel (List TrafficResponsibilityLevel) :=
  ⟨{ source := ⟨⟨.pending "fashi_2000_33" "最高人民法院关于审理交通肇事刑事案件具体应用法律若干问题的解释",
        "2000-11-21", 2, "1"⟩,
        "交通肇事具有下列情形之一的，处3年以下有期徒刑或者拘役：\n（一）死亡1人或者重伤3人以上，负事故全部或者主要责任的；\n（二）死亡3人以上，负事故同等责任的；\n（三）造成公共财产或者他人财产直接损失，负事故全部或者主要责任，无能力赔偿数额在30万元以上的。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2000_33" "最高人民法院关于审理交通肇事刑事案件具体应用法律若干问题的解释",
          "2000-11-21", 1, "1"⟩,
          "从事交通运输人员或者非交通运输人员，违反交通运输管理法规发生重大交通事故，在分清事故责任的基础上，对于构成犯罪的，依照刑法第一百三十三条的规定定罪处罚。"⟩,
        .relatedProvision, "第1条确立在分清事故责任基础上认定犯罪；次要责任或无责任不满足入罪责任门槛。"⟩]
     methods := [.literal, .systematic]
     conclusion := "交通肇事入罪与升档在事故责任维度严格区分全部责任、主要责任、同等责任与次要或无责任四级。"
     scopeNote := "事故责任比例由道路交通事故认定书结合庭审证据依法审查认定。" },
   [.fullResponsibility,
    .primaryResponsibility,
    .equalResponsibility,
    .secondaryOrNoResponsibility]⟩

@[legal_model] def trafficResponsibilityLevelTerms :
    LegalModel.EnumerationMapping trafficResponsibilityLevels :=
  { entries := [
      ("事故全部", [.fullResponsibility]),
      ("主要责任", [.primaryResponsibility]),
      ("同等责任", [.equalResponsibility]),
      ("分清事故责任", [.secondaryOrNoResponsibility])] }

/-- 《法释〔2000〕33号》第2条第2款规定的“致1人以上重伤，负事故全部或者主要责任”六项入罪加害情形。 -/
@[legal_model, legal_non_action] inductive TrafficArt2Para2Aggravator where
  | alcoholOrDrugDriving
  | unlicensedDriving
  | knownDefectiveSafetyDevice
  | knownUnregisteredOrScrappedVehicle
  | seriousOverloading
  | fleeingSceneToEvadeProsecution
  deriving DecidableEq, Repr

@[legal_model] def trafficArt2Para2Aggravators :
    LegalModel (List TrafficArt2Para2Aggravator) :=
  ⟨{ source := ⟨⟨.pending "fashi_2000_33" "最高人民法院关于审理交通肇事刑事案件具体应用法律若干问题的解释",
        "2000-11-21", 2, "2"⟩,
        "交通肇事致1人以上重伤，负事故全部或者主要责任，并具有下列情形之一的，以交通肇事罪定罪处罚：\n（一）酒后、吸食毒品后驾驶机动车辆的；\n（二）无驾驶资格驾驶机动车辆的；\n（三）明知是安全装置不全或者安全机件失灵的机动车辆而驾驶的；\n（四）明知是无牌证或者已报废的机动车辆而驾驶的；\n（五）严重超载驾驶的；\n（六）为逃避法律追究逃离事故现场的。"⟩
     methods := [.literal]
     conclusion := "致1人以上重伤且负全部或主要责任时，具备酒驾毒驾、无证驾驶、明知安全装置不全或失灵、明知无牌证或报废、严重超载或为逃避法律追究逃离现场六项情形之一的，以交通肇事罪定罪处罚。"
     scopeNote := "第（六）项逃离事故现场已作为基础档入罪要件使用时，受第3条反重复评价规则约束。" },
   [.alcoholOrDrugDriving,
    .unlicensedDriving,
    .knownDefectiveSafetyDevice,
    .knownUnregisteredOrScrappedVehicle,
    .seriousOverloading,
    .fleeingSceneToEvadeProsecution]⟩

@[legal_model] def trafficArt2Para2AggravatorTerms :
    LegalModel.EnumerationMapping trafficArt2Para2Aggravators :=
  { entries := [
      ("酒后、吸食毒品后驾驶", [.alcoholOrDrugDriving]),
      ("无驾驶资格驾驶", [.unlicensedDriving]),
      ("安全装置不全", [.knownDefectiveSafetyDevice]),
      ("无牌证或者已报废", [.knownUnregisteredOrScrappedVehicle]),
      ("严重超载驾驶", [.seriousOverloading]),
      ("逃离事故现场", [.fleeingSceneToEvadeProsecution])] }

/-- 《法释〔2000〕33号》第5条第2款与第7条涉及的四类指使或强令主体身份。 -/
@[legal_model, legal_non_action] inductive TrafficInstigatorRole where
  | unitSupervisor
  | vehicleOwner
  | vehicleContractor
  | passenger
  deriving DecidableEq, Repr

@[legal_model] def trafficInstigatorRoles :
    LegalModel (List TrafficInstigatorRole) :=
  ⟨{ source := ⟨⟨.pending "fashi_2000_33" "最高人民法院关于审理交通肇事刑事案件具体应用法律若干问题的解释",
        "2000-11-21", 5, "2"⟩,
        "交通肇事后，单位主管人员、机动车辆所有人、承包人或者乘车人指使肇事人逃逸，致使被害人因得不到救助而死亡的，以交通肇事罪的共犯论处。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2000_33" "最高人民法院关于审理交通肇事刑事案件具体应用法律若干问题的解释",
          "2000-11-21", 7, "1"⟩,
          "单位主管人员、机动车辆所有人或者机动车辆承包人指使、强令他人违章驾驶造成重大交通事故，具有本解释第二条规定情形之一的，以交通肇事罪定罪处罚。"⟩,
        .relatedProvision, "第7条事前指使、强令违章驾驶入罪主体仅限前三类，不包含普通乘车人。"⟩]
     methods := [.literal, .systematic]
     conclusion := "事后指使逃逸致死共犯涵盖单位主管人员、机动车辆所有人、承包人、乘车人四类主体；事前指使强令违章驾驶入罪主体仅涵盖单位主管人员、所有人、承包人三类主体。"
     scopeNote := "普通乘车人事后指使逃逸致人死亡构成共犯，但无管理支配关系的普通乘车人不属于第7条主体。" },
   [.unitSupervisor, .vehicleOwner, .vehicleContractor, .passenger]⟩

@[legal_model] def trafficInstigatorRoleTerms :
    LegalModel.EnumerationMapping trafficInstigatorRoles :=
  { entries := [
      ("单位主管人员", [.unitSupervisor]),
      ("机动车辆所有人", [.vehicleOwner]),
      ("承包人", [.vehicleContractor]),
      ("乘车人", [.passenger])] }

/-- 《刑法》第234条第1款、第2款故意伤害罪的三级实害等级。 -/
@[legal_model, legal_non_action] inductive Art234BodilyHarmGrade where
  | minorBodilyInjury
  | ordinarySeriousInjury
  | deathOrExtremeCrueltySevereDisability
  deriving DecidableEq, Repr

@[legal_model] def art234BodilyHarmGrades :
    LegalModel (List Art234BodilyHarmGrade) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 234 "2"
        "犯前款罪，致人重伤的，处三年以上十年以下有期徒刑；致人死亡或者以特别残忍手段致人重伤造成严重残疾的，处十年以上有期徒刑、无期徒刑或者死刑。本法另有规定的，依照规定。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 234 "1"
          "故意伤害他人身体的，处三年以下有期徒刑、拘役或者管制。",
        .relatedProvision, "第234条第1款基础故意伤害（轻伤）档位。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第234条按轻伤基础档、普通重伤档、致人死亡或以特别残忍手段致重伤造成严重残疾档三级递进配置法定刑。"
     scopeNote := "法医临床人体损伤程度鉴定标准由专门司法鉴定规范核定。" },
   [.minorBodilyInjury, .ordinarySeriousInjury, .deathOrExtremeCrueltySevereDisability]⟩

@[legal_model] def art234BodilyHarmGradeTerms :
    LegalModel.EnumerationMapping art234BodilyHarmGrades :=
  { entries := [
      ("故意伤害他人身体的", [.minorBodilyInjury]),
      ("致人重伤的", [.ordinarySeriousInjury]),
      ("造成严重残疾的", [.deathOrExtremeCrueltySevereDisability])] }

/-- 交通肇事及事后逃逸、带离隐藏遗弃或非公共交通范围分流的六类罪名与刑档归属。 -/
@[legal_model, legal_non_action] inductive TrafficDispositionCharge where
  | art133Tier1Basic
  | art133Tier2FlightOrEgregious
  | art133Tier3DeathByFlight
  | art232IntentionalHomicide
  | art234Para2IntentionalInjury
  | outsidePublicTrafficStatutoryRoute
  deriving DecidableEq, Repr

@[legal_model] def trafficDispositionCharges :
    LegalModel (List TrafficDispositionCharge) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 133 "1"
        "违反交通运输管理法规，因而发生重大事故，致人重伤、死亡或者使公私财产遭受重大损失的，处三年以下有期徒刑或者拘役；交通运输肇事后逃逸或者有其他特别恶劣情节的，处三年以上七年以下有期徒刑；因逃逸致人死亡的，处七年以上有期徒刑。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 232 "1"
          "故意杀人的，处死刑、无期徒刑或者十年以上有期徒刑；情节较轻的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "带离事故现场隐藏或遗弃致使被害人无法得到救助而死亡的，转化为第232条故意杀人罪。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 234 "2"
          "犯前款罪，致人重伤的，处三年以上十年以下有期徒刑；致人死亡或者以特别残忍手段致人重伤造成严重残疾的，处十年以上有期徒刑、无期徒刑或者死刑。本法另有规定的，依照规定。",
        .relatedProvision, "带离现场隐藏或遗弃致严重残疾转化为第234条第2款故意伤害罪；公共交通管理范围外另依其他规定定罪。"⟩]
     methods := [.literal, .systematic]
     conclusion := "交通事故刑事归责涵盖第133条三档梯度、事后隐藏遗弃向第232条或第234条第2款转化，以及公共交通管理范围外向重大责任事故等其他规定分流。"
     scopeNote := "公共交通管理范围外的具体罪名（第134条、第135条、第233条等）由生产安全与过失致死模块另核。" },
   [.art133Tier1Basic,
    .art133Tier2FlightOrEgregious,
    .art133Tier3DeathByFlight,
    .art232IntentionalHomicide,
    .art234Para2IntentionalInjury,
    .outsidePublicTrafficStatutoryRoute]⟩

@[legal_model] def trafficDispositionChargeTerms :
    LegalModel.EnumerationMapping trafficDispositionCharges :=
  { entries := [
      ("处三年以下有期徒刑或者拘役", [.art133Tier1Basic]),
      ("处三年以上七年以下有期徒刑", [.art133Tier2FlightOrEgregious]),
      ("因逃逸致人死亡的", [.art133Tier3DeathByFlight]),
      ("故意杀人的", [.art232IntentionalHomicide]),
      ("致人重伤的", [.art234Para2IntentionalInjury]),
      ("本法另有规定的，依照规定", [.outsidePublicTrafficStatutoryRoute])] }

/-- 判定事故责任是否属于“全部或者主要责任”。 -/
@[legal_model] def trafficIsFullOrPrimary : TrafficResponsibilityLevel → Bool
  | .fullResponsibility => true
  | .primaryResponsibility => true
  | .equalResponsibility => false
  | .secondaryOrNoResponsibility => false

/-- 《法释〔2000〕33号》第9条各省、自治区、直辖市高级人民法院确定无能力赔偿起点数额标准的法定幅度核验（单位：分）：
第一档起点须在 `30万元..60万元`（`30_000_000..60_000_000` 分）闭区间，第二档起点须在 `60万元..100万元`（`60_000_000..100_000_000` 分）闭区间。 -/
@[legal_model] def trafficLocalLossThresholdsValid :
    LegalModel (Nat × Nat → Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2000_33" "最高人民法院关于审理交通肇事刑事案件具体应用法律若干问题的解释",
        "2000-11-21", 9, "1"⟩,
        "各省、自治区、直辖市高级人民法院可以根据本地实际情况，在30万元至60万元、60万元至100万元的幅度内，确定本地区执行本解释第二条第一款第（三）项、第四条第（三）项的起点数额标准，并报最高人民法院备案。"⟩
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 99 "1"
          "本法所称以上、以下、以内，包括本数。",
        .relatedProvision, "幅度上下限端点均包含本数。"⟩]
     methods := [.literal, .systematic]
     conclusion := "省级高院备案的无能力赔偿直接财产损失起点标准，第一档须位于 30_000_000..60_000_000 分，第二档须位于 60_000_000..100_000_000 分。"
     scopeNote := "未另行上调时按司法解释基准 30_000_000 分（30万元）与 60_000_000 分（60万元）执行。" },
   fun (tier1Fen, tier2Fen) =>
     decide (30_000_000 ≤ tier1Fen ∧ tier1Fen ≤ 60_000_000 ∧
             60_000_000 ≤ tier2Fen ∧ tier2Fen ≤ 100_000_000)⟩

/-- 《法释〔2000〕33号》第2条第1款三项基础入罪条件核验（输入第一档无能力赔偿损失门槛，默认 `30_000_000` 分）。 -/
@[legal_model] def trafficArt2Para1Satisfied (tier1LossFen : Nat)
    (r : TrafficResponsibilityLevel) (deaths seriousInjuries uncompensatedLossFen : Nat) : Bool :=
  (trafficIsFullOrPrimary r &&
    (decide (1 ≤ deaths) || decide (3 ≤ seriousInjuries) || decide (tier1LossFen ≤ uncompensatedLossFen))) ||
  (decide (r = .equalResponsibility) && decide (3 ≤ deaths))

/-- 《法释〔2000〕33号》第2条第2款第（一）至（五）项“非逃逸类”重伤入罪条件核验（供第3条反重复评价精确引用）。 -/
@[legal_model] def trafficArt2Para2Items1To5Satisfied
    (r : TrafficResponsibilityLevel) (seriousInjuries : Nat)
    (aggravator : TrafficArt2Para2Aggravator → Bool) : Bool :=
  trafficIsFullOrPrimary r &&
  decide (1 ≤ seriousInjuries) &&
  (aggravator .alcoholOrDrugDriving ||
   aggravator .unlicensedDriving ||
   aggravator .knownDefectiveSafetyDevice ||
   aggravator .knownUnregisteredOrScrappedVehicle ||
   aggravator .seriousOverloading)

/-- 《法释〔2000〕33号》第2条第2款第（六）项“为逃避法律追究逃离事故现场”重伤入罪条件核验。 -/
@[legal_model] def trafficArt2Para2Item6FlightSatisfied
    (r : TrafficResponsibilityLevel) (seriousInjuries : Nat)
    (aggravator : TrafficArt2Para2Aggravator → Bool) : Bool :=
  trafficIsFullOrPrimary r &&
  decide (1 ≤ seriousInjuries) &&
  aggravator .fleeingSceneToEvadeProsecution

/-- 《法释〔2000〕33号》第3条“交通运输肇事后逃逸”（升入3至7年档）核验：
严格限缩于已具备第2条第1款或第2条第2款第（一）至（五）项情形之一而逃跑，排除仅靠第2条第2款第（六）项逃离现场入罪情形。 -/
@[legal_model] def trafficArt3EscalatedFlightSatisfied (tier1LossFen : Nat)
    (r : TrafficResponsibilityLevel) (deaths seriousInjuries uncompensatedLossFen : Nat)
    (aggravator : TrafficArt2Para2Aggravator → Bool) : Bool :=
  (trafficArt2Para1Satisfied tier1LossFen r deaths seriousInjuries uncompensatedLossFen ||
   trafficArt2Para2Items1To5Satisfied r seriousInjuries aggravator) &&
  aggravator .fleeingSceneToEvadeProsecution

/-- 《法释〔2000〕33号》第4条“有其他特别恶劣情节”（升入3至7年档）核验（默认第二档损失门槛 `60_000_000` 分）。 -/
@[legal_model] def trafficArt4EspeciallyEgregiousSatisfied (tier2LossFen : Nat)
    (r : TrafficResponsibilityLevel) (deaths seriousInjuries uncompensatedLossFen : Nat) : Bool :=
  (trafficIsFullOrPrimary r &&
    (decide (2 ≤ deaths) || decide (5 ≤ seriousInjuries) || decide (tier2LossFen ≤ uncompensatedLossFen))) ||
  (decide (r = .equalResponsibility) && decide (6 ≤ deaths))

/-- 《刑法》第232条故意杀人罪双档量刑模型：输入 `(故意杀人成立, 情节较轻)`。 -/
@[legal_model] def evaluateArt232Homicide :
    LegalModel (FactStatus × FactStatus → FactStatus × Option PublicSafetySentenceBand) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 232 "1"
        "故意杀人的，处死刑、无期徒刑或者十年以上有期徒刑；情节较轻的，处三年以上十年以下有期徒刑。"
     methods := [.literal]
     conclusion := "故意杀人罪基本档处死刑、无期徒刑或者十年以上有期徒刑（120个月以上）；情节较轻的处三年以上十年以下有期徒刑（36..120个月），均不设罚金刑。"
     scopeNote := "情节较轻待核定时保留犯罪成立状态而暂不输出单一刑档。"
     externalFacts := ["故意剥夺他人生命事实及是否属于情节较轻。"] },
   fun (homicide, minor) =>
     match homicide with
     | .established =>
       match minor with
       | .negated => (.established, some ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩)
       | .established => (.established, some ⟨.threeToTenYearsFixedTerm, .noFine⟩)
       | .undetermined => (.established, none)
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)⟩

/-- 《刑法》第234条第1款、第2款故意伤害罪三档量刑模型：输入 `(故意伤害成立, 损伤实害等级)`。 -/
@[legal_model] def evaluateArt234IntentionalInjury :
    LegalModel (FactStatus × Art234BodilyHarmGrade → FactStatus × Option PublicSafetySentenceBand) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 234 "2"
        "犯前款罪，致人重伤的，处三年以上十年以下有期徒刑；致人死亡或者以特别残忍手段致人重伤造成严重残疾的，处十年以上有期徒刑、无期徒刑或者死刑。本法另有规定的，依照规定。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 234 "1"
          "故意伤害他人身体的，处三年以下有期徒刑、拘役或者管制。",
        .relatedProvision, "故意伤害致轻伤适用第1款三年以下有期徒刑、拘役或者管制。"⟩]
     methods := [.literal, .systematic]
     conclusion := "故意伤害致轻伤处 0..36 个月，致普通重伤处 36..120 个月，致人死亡或以特别残忍手段致重伤造成严重残疾处 120 个月以上、无期徒刑或者死刑，均不设罚金刑。"
     scopeNote := "“本法另有规定的，依照规定”衔接抢劫致伤、强奸致伤等特别法条。"
     externalFacts := ["故意伤害行为成立状态及法医鉴定的轻伤、重伤或死亡/特别残忍手段致严重残疾等级。"] },
   fun (injuryAct, grade) =>
     match injuryAct with
     | .established =>
       let tier :=
         match grade with
         | .minorBodilyInjury => .upToThreeYearsDetentionOrSurveillance
         | .ordinarySeriousInjury => .threeToTenYearsFixedTerm
         | .deathOrExtremeCrueltySevereDisability => .tenYearsOrMoreLifeOrDeath
       (.established, some ⟨tier, .noFine⟩)
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)⟩

/-- 第133条与《法释〔2000〕33号》第1至6条、第8至9条综合案件事实结构。 -/
@[legal_model] structure TrafficAccidentFacts where
  inPublicTrafficScope : FactStatus
  violatedTrafficRegulation : FactStatus
  responsibility : TrafficResponsibilityLevel
  deaths : Nat
  seriousInjuries : Nat
  uncompensatedDirectLossFen : Nat
  tier1LossThresholdFen : Nat := 30_000_000
  tier2LossThresholdFen : Nat := 60_000_000
  aggravator : TrafficArt2Para2Aggravator → Bool
  deathCausedByLackOfRescueAfterFlight : FactStatus
  carriedAwayHidOrAbandonedVictim : FactStatus
  hidingCausedDeath : FactStatus
  hidingCausedSevereDisability : FactStatus

/-- 第133条 ×《法释〔2000〕33号》第1至6条、第8条完整定罪、升档、反重复评价与故意杀人/故意伤害转化模型。 -/
@[legal_model] def evaluateArt133TrafficAccident :
    LegalModel (TrafficAccidentFacts → FactStatus × Option (TrafficDispositionCharge × PublicSafetySentenceBand)) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 133 "1"
        "违反交通运输管理法规，因而发生重大事故，致人重伤、死亡或者使公私财产遭受重大损失的，处三年以下有期徒刑或者拘役；交通运输肇事后逃逸或者有其他特别恶劣情节的，处三年以上七年以下有期徒刑；因逃逸致人死亡的，处七年以上有期徒刑。"
     supporting := [
       ⟨⟨⟨.pending "fashi_2000_33" "最高人民法院关于审理交通肇事刑事案件具体应用法律若干问题的解释",
          "2000-11-21", 2, "1"⟩,
          "交通肇事具有下列情形之一的，处3年以下有期徒刑或者拘役：\n（一）死亡1人或者重伤3人以上，负事故全部或者主要责任的；\n（二）死亡3人以上，负事故同等责任的；\n（三）造成公共财产或者他人财产直接损失，负事故全部或者主要责任，无能力赔偿数额在30万元以上的。"⟩,
        .authoritativeInterpretation, "第2条第1款基础档入罪矩阵（1:3 责任死亡比及 30 万元无能力赔偿数额）。"⟩,
       ⟨⟨⟨.pending "fashi_2000_33" "最高人民法院关于审理交通肇事刑事案件具体应用法律若干问题的解释",
          "2000-11-21", 2, "2"⟩,
          "交通肇事致1人以上重伤，负事故全部或者主要责任，并具有下列情形之一的，以交通肇事罪定罪处罚：\n（一）酒后、吸食毒品后驾驶机动车辆的；\n（二）无驾驶资格驾驶机动车辆的；\n（三）明知是安全装置不全或者安全机件失灵的机动车辆而驾驶的；\n（四）明知是无牌证或者已报废的机动车辆而驾驶的；\n（五）严重超载驾驶的；\n（六）为逃避法律追究逃离事故现场的。"⟩,
        .authoritativeInterpretation, "第2条第2款 1 人重伤加六类情节入罪。"⟩,
       ⟨⟨⟨.pending "fashi_2000_33" "最高人民法院关于审理交通肇事刑事案件具体应用法律若干问题的解释",
          "2000-11-21", 3, "1"⟩,
          "“交通运输肇事后逃逸”，是指行为人具有本解释第二条第一款规定和第二款第（一）至（五）项规定的情形之一，在发生交通事故后，为逃避法律追究而逃跑的行为。"⟩,
        .authoritativeInterpretation, "第3条限定逃逸升档前提，禁止将第2条第2款第（六）项逃离现场重复用于升入 3..7 年档。"⟩,
       ⟨⟨⟨.pending "fashi_2000_33" "最高人民法院关于审理交通肇事刑事案件具体应用法律若干问题的解释",
          "2000-11-21", 4, "1"⟩,
          "交通肇事具有下列情形之一的，属于“有其他特别恶劣情节”，处3年以上7年以下有期徒刑：\n（一）死亡2人以上或者重伤5人以上，负事故全部或者主要责任的；\n（二）死亡6人以上，负事故同等责任的；\n（三）造成公共财产或者他人财产直接损失，负事故全部或者主要责任，无能力赔偿数额在60万元以上的。"⟩,
        .authoritativeInterpretation, "第4条其他特别恶劣情节升入 3..7 年档（2:6 责任死亡比及 60 万元无能力赔偿数额）。"⟩,
       ⟨⟨⟨.pending "fashi_2000_33" "最高人民法院关于审理交通肇事刑事案件具体应用法律若干问题的解释",
          "2000-11-21", 5, "1"⟩,
          "“因逃逸致人死亡”，是指行为人在交通肇事后为逃避法律追究而逃跑，致使被害人因得不到救助而死亡的情形。"⟩,
        .authoritativeInterpretation, "第5条第1款要求逃逸与被害人因得不到救助而死亡之间存在因果关系；当场死亡后逃逸不升入第三档。"⟩,
       ⟨⟨⟨.pending "fashi_2000_33" "最高人民法院关于审理交通肇事刑事案件具体应用法律若干问题的解释",
          "2000-11-21", 6, "1"⟩,
          "行为人在交通肇事后为逃避法律追究，将被害人带离事故现场后隐藏或者遗弃，致使被害人无法得到救助而死亡或者严重残疾的，应当分别依照刑法第二百三十二条、第二百三十四条第二款的规定，以故意杀人罪或者故意伤害罪定罪处罚。"⟩,
        .authoritativeInterpretation, "第6条带离事故现场隐藏或遗弃致死/严重残疾分别转化为第232条故意杀人罪与第234条第2款故意伤害罪。"⟩,
       ⟨⟨⟨.pending "fashi_2000_33" "最高人民法院关于审理交通肇事刑事案件具体应用法律若干问题的解释",
          "2000-11-21", 8, "1"⟩,
          "在实行公共交通管理的范围内发生重大交通事故的，依照刑法第一百三十三条和本解释的有关规定办理。"⟩,
        .authoritativeInterpretation, "第8条公共交通管理范围内适用第133条，范围外分流至第134、135、233条等。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 232 "1"
          "故意杀人的，处死刑、无期徒刑或者十年以上有期徒刑；情节较轻的，处三年以上十年以下有期徒刑。",
        .relatedProvision, "第6条隐藏遗弃致人死亡转致罪刑规定。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 234 "2"
          "犯前款罪，致人重伤的，处三年以上十年以下有期徒刑；致人死亡或者以特别残忍手段致人重伤造成严重残疾的，处十年以上有期徒刑、无期徒刑或者死刑。本法另有规定的，依照规定。",
        .relatedProvision, "第6条隐藏遗弃致人严重残疾转致罪刑规定。"⟩]
     methods := [.literal, .systematic]
     conclusion := "公共交通管理范围内违章肇事后：若带离现场隐藏遗弃致死或严重残疾，优先转化为第232条故意杀人罪或第234条第2款故意伤害罪；否则依救助因果认定第133条第三档（84..180个月），依第3条反重复评价后的逃逸或第4条特别恶劣情节认定第二档（36..84个月），其余达第2条门槛的认定第一档（0..36个月）。"
     scopeNote := "公共交通管理范围外发生致人伤亡或重大财产损失事故的，输出 `.outsidePublicTrafficStatutoryRoute` 提示转依第134、135、233条核定。"
     externalFacts := ["是否处于公共交通管理范围、违章事实、事故责任等级、死亡与重伤人数、无能力赔偿直接财产损失分值、六项加害情节、逃逸致失救死亡因果及是否带离现场隐藏遗弃致死或致残。"] },
   fun f =>
     match f.violatedTrafficRegulation with
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)
     | .established =>
       match f.inPublicTrafficScope with
       | .undetermined => (.undetermined, none)
       | .negated =>
         if decide (1 ≤ f.deaths ∨ 1 ≤ f.seriousInjuries ∨ f.tier1LossThresholdFen ≤ f.uncompensatedDirectLossFen) then
           (.established,
            some (.outsidePublicTrafficStatutoryRoute, ⟨.upToThreeYearsOrDetention, .noFine⟩))
         else
           (.negated, none)
       | .established =>
         -- 优先核验《法释〔2000〕33号》第6条带离事故现场隐藏或遗弃致死/严重残疾的故意犯罪转化
         match f.carriedAwayHidOrAbandonedVictim with
         | .undetermined => (.undetermined, none)
         | .established =>
           match f.hidingCausedDeath with
           | .established =>
             (.established,
              some (.art232IntentionalHomicide, ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩))
           | .undetermined => (.undetermined, none)
           | .negated =>
             match f.hidingCausedSevereDisability with
             | .established =>
               (.established,
                some (.art234Para2IntentionalInjury, ⟨.threeToTenYearsFixedTerm, .noFine⟩))
             | .undetermined => (.undetermined, none)
             | .negated => (.negated, none)
         | .negated =>
           let art2_1 := trafficArt2Para1Satisfied f.tier1LossThresholdFen
             f.responsibility f.deaths f.seriousInjuries f.uncompensatedDirectLossFen
           let art2_2_pre := trafficArt2Para2Items1To5Satisfied
             f.responsibility f.seriousInjuries f.aggravator
           let art2_2_flight := trafficArt2Para2Item6FlightSatisfied
             f.responsibility f.seriousInjuries f.aggravator
           let basicConviction := art2_1 || art2_2_pre || art2_2_flight
           let escalatedFlight := trafficArt3EscalatedFlightSatisfied f.tier1LossThresholdFen
             f.responsibility f.deaths f.seriousInjuries f.uncompensatedDirectLossFen f.aggravator
           let art4Egregious := trafficArt4EspeciallyEgregiousSatisfied f.tier2LossThresholdFen
             f.responsibility f.deaths f.seriousInjuries f.uncompensatedDirectLossFen
           let fled := f.aggravator .fleeingSceneToEvadeProsecution
           -- 《法释〔2000〕33号》第5条第1款“因逃逸致人死亡”：须具备交通肇事入罪或肇事逃逸前提、实施逃逸且致使被害人因得不到救助而死亡
           if fled && decide (1 ≤ f.deaths) && basicConviction then
             match f.deathCausedByLackOfRescueAfterFlight with
             | .established =>
               (.established,
                some (.art133Tier3DeathByFlight, ⟨.sevenToFifteenYearsFixedTerm, .noFine⟩))
             | .undetermined => (.established, none)
             | .negated =>
               if escalatedFlight || art4Egregious then
                 (.established,
                  some (.art133Tier2FlightOrEgregious, ⟨.threeToSevenYearsFixedTerm, .noFine⟩))
               else
                 (.established,
                  some (.art133Tier1Basic, ⟨.upToThreeYearsOrDetention, .noFine⟩))
           else if !basicConviction then
             (.negated, none)
           else if escalatedFlight || art4Egregious then
             (.established,
              some (.art133Tier2FlightOrEgregious, ⟨.threeToSevenYearsFixedTerm, .noFine⟩))
           else
             (.established,
              some (.art133Tier1Basic, ⟨.upToThreeYearsOrDetention, .noFine⟩))⟩

/-- 《法释〔2000〕33号》第5条第2款（事后指使逃逸致死共犯）与第7条（事前指使、强令违章驾驶入罪）双场景事实结构。 -/
@[legal_model] structure TrafficInstigationFacts where
  role : TrafficInstigatorRole
  instigatedPostAccidentFlight : FactStatus
  flightCausedDeathForLackOfRescue : FactStatus
  orderedPreAccidentRuleViolation : FactStatus
  causedArt2MajorTrafficAccident : FactStatus

/-- 《法释〔2000〕33号》第5条第2款与第7条归责模型：
返回 `(第5条第2款因逃逸致人死亡共犯成立状态, 第7条指使强令违章驾驶交通肇事罪成立状态)`。 -/
@[legal_model] def evaluateTrafficInstigatorLiability :
    LegalModel (TrafficInstigationFacts → FactStatus × FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2000_33" "最高人民法院关于审理交通肇事刑事案件具体应用法律若干问题的解释",
        "2000-11-21", 5, "2"⟩,
        "交通肇事后，单位主管人员、机动车辆所有人、承包人或者乘车人指使肇事人逃逸，致使被害人因得不到救助而死亡的，以交通肇事罪的共犯论处。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2000_33" "最高人民法院关于审理交通肇事刑事案件具体应用法律若干问题的解释",
          "2000-11-21", 7, "1"⟩,
          "单位主管人员、机动车辆所有人或者机动车辆承包人指使、强令他人违章驾驶造成重大交通事故，具有本解释第二条规定情形之一的，以交通肇事罪定罪处罚。"⟩,
        .relatedProvision, "第7条事前指使、强令违章驾驶入罪仅覆盖单位主管人员、机动车辆所有人、机动车辆承包人，不含普通乘车人。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 133 "1"
          "违反交通运输管理法规，因而发生重大事故，致人重伤、死亡或者使公私财产遭受重大损失的，处三年以下有期徒刑或者拘役；交通运输肇事后逃逸或者有其他特别恶劣情节的，处三年以上七年以下有期徒刑；因逃逸致人死亡的，处七年以上有期徒刑。",
        .relatedProvision, "共犯与指使强令责任均归入第133条交通肇事罪评价。"⟩]
     methods := [.literal, .systematic]
     conclusion := "四类主体（含乘车人）事后指使肇事人逃逸致使被害人因得不到救助而死亡的，均成立交通肇事罪共犯；而事前指使、强令他人违章驾驶造成第2条重大交通事故的，仅单位主管人员、所有人、承包人三类主体以交通肇事罪定罪处罚，普通乘车人不在此列。"
     scopeNote := "普通乘车人若使用暴力或抢控驾驶操纵装置危及公共交通工具安全的，另依第133条之二或第114、115条评价。"
     externalFacts := ["主体身份、事后指使逃逸及致失救死亡因果、事前指使强令违章驾驶及第2条重大事故结果。"] },
   fun f =>
     let art5Para2Accomplice :=
       f.instigatedPostAccidentFlight.and f.flightCausedDeathForLackOfRescue
     let eligibleForArt7 : Bool :=
       match f.role with
       | .unitSupervisor => true
       | .vehicleOwner => true
       | .vehicleContractor => true
       | .passenger => false
     let art7Principal :=
       (FactStatus.ofBool eligibleForArt7).and
         (f.orderedPreAccidentRuleViolation.and f.causedArt2MajorTrafficAccident)
     (art5Para2Accomplice, art7Principal)⟩

theorem art114And115_contrast_with_art133TrafficAccident :
    -- 1. 尚未造成严重后果阶段：第114条故意危险方法已处 36..120 个月，第133条过失违章驾驶不构成犯罪
    evaluateArt114And115.expected
      ⟨.otherDangerousMethod, .intentional, .established, .established, .negated, .negated, .negated⟩ =
      (.established, some (.art114ConcreteEndangerment, ⟨.threeToTenYearsFixedTerm, .noFine⟩)) ∧
    evaluateArt133TrafficAccident.expected
      { inPublicTrafficScope := .established
        violatedTrafficRegulation := .established
        responsibility := .fullResponsibility
        deaths := 0
        seriousInjuries := 0
        uncompensatedDirectLossFen := 0
        aggravator := fun _ => false
        deathCausedByLackOfRescueAfterFlight := .negated
        carriedAwayHidOrAbandonedVictim := .negated
        hidingCausedDeath := .negated
        hidingCausedSevereDisability := .negated } = (.negated, none) ∧
    -- 2. 同致 1 人死亡（无逃逸）：第115条第1款故意实害犯起刑 120 个月且可处无期/死刑；第115条第2款过失标准档处 36..84 个月；第133条负全责仅处第一档 0..36 个月
    evaluateArt114And115.expected
      ⟨.otherDangerousMethod, .intentional, .established, .established, .established, .negated, .negated⟩ =
      (.established, some (.art115Para1IntentionalResult, ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩)) ∧
    evaluateArt114And115.expected
      ⟨.otherDangerousMethod, .negligent, .established, .established, .established, .negated, .negated⟩ =
      (.established, some (.art115Para2NegligentStandard, ⟨.threeToSevenYearsFixedTerm, .noFine⟩)) ∧
    evaluateArt133TrafficAccident.expected
      { inPublicTrafficScope := .established
        violatedTrafficRegulation := .established
        responsibility := .fullResponsibility
        deaths := 1
        seriousInjuries := 0
        uncompensatedDirectLossFen := 0
        aggravator := fun _ => false
        deathCausedByLackOfRescueAfterFlight := .negated
        carriedAwayHidOrAbandonedVictim := .negated
        hidingCausedDeath := .negated
        hidingCausedSevereDisability := .negated } =
      (.established, some (.art133Tier1Basic, ⟨.upToThreeYearsOrDetention, .noFine⟩)) ∧
    -- 3. 即便至第133条最高档“因逃逸致人死亡”（84..180 个月），其有期徒刑封顶 180 个月且禁止适用无期或死刑
    publicSafetyMonthBounds.expected .sevenToFifteenYearsFixedTerm = (84, some 180) ∧
    publicSafetyAllowsLifeOrDeath.expected .sevenToFifteenYearsFixedTerm = false ∧
    publicSafetyAllowsLifeOrDeath.expected .tenYearsOrMoreLifeOrDeath = true := by
  decide

theorem art133Tier1Basic_matrix_iff_and_fen_count_boundaries :
    -- 第2条第1款全称刻画与 ±1 边界（1死/3重伤/30_000_000分全主责；3死同责；次责排除）
    (∀ (r : TrafficResponsibilityLevel) (d s loss : Nat),
      trafficArt2Para1Satisfied 30_000_000 r d s loss = true ↔
        (((r = .fullResponsibility ∨ r = .primaryResponsibility) ∧
          (1 ≤ d ∨ 3 ≤ s ∨ 30_000_000 ≤ loss)) ∨
         (r = .equalResponsibility ∧ 3 ≤ d))) ∧
    trafficArt2Para1Satisfied 30_000_000 .fullResponsibility 1 0 0 = true ∧
    trafficArt2Para1Satisfied 30_000_000 .primaryResponsibility 0 3 0 = true ∧
    trafficArt2Para1Satisfied 30_000_000 .primaryResponsibility 0 2 0 = false ∧
    trafficArt2Para1Satisfied 30_000_000 .fullResponsibility 0 0 29_999_999 = false ∧
    trafficArt2Para1Satisfied 30_000_000 .fullResponsibility 0 0 30_000_000 = true ∧
    trafficArt2Para1Satisfied 30_000_000 .equalResponsibility 2 10 90_000_000 = false ∧
    trafficArt2Para1Satisfied 30_000_000 .equalResponsibility 3 0 0 = true ∧
    trafficArt2Para1Satisfied 30_000_000 .secondaryOrNoResponsibility 10 10 90_000_000 = false ∧
    -- 第2条第2款六项情节各自独立使“1人重伤+全/主责”进入交通肇事罪第一档（0..36个月）
    (∀ a : TrafficArt2Para2Aggravator,
      evaluateArt133TrafficAccident.expected
        { inPublicTrafficScope := .established
          violatedTrafficRegulation := .established
          responsibility := .fullResponsibility
          deaths := 0
          seriousInjuries := 1
          uncompensatedDirectLossFen := 0
          aggravator := fun x => decide (x = a)
          deathCausedByLackOfRescueAfterFlight := .negated
          carriedAwayHidOrAbandonedVictim := .negated
          hidingCausedDeath := .negated
          hidingCausedSevereDisability := .negated } =
        (.established, some (.art133Tier1Basic, ⟨.upToThreeYearsOrDetention, .noFine⟩))) := by
  refine ⟨?_, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, ?_⟩
  · intro r d s loss
    cases r <;>
      simp [trafficArt2Para1Satisfied, trafficIsFullOrPrimary, Bool.or_eq_true, or_assoc]
  · intro a
    cases a <;> decide

theorem art133AntiDoubleCounting_flight_entry_cannot_self_escalate :
    -- 1. 仅致 1 人或 2 人重伤（0死、无能力赔偿 < 30万元、无前五项违章情节）且负全/主责时：
    --    不逃逸则不构成犯罪；逃离事故现场依第2条第2款第（六）项进入第一档（0..36个月），绝不重复评价升入第二档（36..84个月）！
    (∀ (r : TrafficResponsibilityLevel) (inj : Nat),
      (r = .fullResponsibility ∨ r = .primaryResponsibility) →
      (inj = 1 ∨ inj = 2) →
      evaluateArt133TrafficAccident.expected
        { inPublicTrafficScope := .established
          violatedTrafficRegulation := .established
          responsibility := r
          deaths := 0
          seriousInjuries := inj
          uncompensatedDirectLossFen := 29_999_999
          aggravator := fun _ => false
          deathCausedByLackOfRescueAfterFlight := .negated
          carriedAwayHidOrAbandonedVictim := .negated
          hidingCausedDeath := .negated
          hidingCausedSevereDisability := .negated } = (.negated, none) ∧
      evaluateArt133TrafficAccident.expected
        { inPublicTrafficScope := .established
          violatedTrafficRegulation := .established
          responsibility := r
          deaths := 0
          seriousInjuries := inj
          uncompensatedDirectLossFen := 29_999_999
          aggravator := fun x => decide (x = .fleeingSceneToEvadeProsecution)
          deathCausedByLackOfRescueAfterFlight := .negated
          carriedAwayHidOrAbandonedVictim := .negated
          hidingCausedDeath := .negated
          hidingCausedSevereDisability := .negated } =
        (.established, some (.art133Tier1Basic, ⟨.upToThreeYearsOrDetention, .noFine⟩))) ∧
    -- 2. 反之，一旦同时具备第2条第2款第（一）至（五）项任一事前违章情节（基础入罪已由该项独立完成），事后逃跑即依第3条合法升入第二档（36..84个月）
    (∀ a : TrafficArt2Para2Aggravator,
      a ≠ .fleeingSceneToEvadeProsecution →
      evaluateArt133TrafficAccident.expected
        { inPublicTrafficScope := .established
          violatedTrafficRegulation := .established
          responsibility := .primaryResponsibility
          deaths := 0
          seriousInjuries := 1
          uncompensatedDirectLossFen := 0
          aggravator := fun x => decide (x = a ∨ x = .fleeingSceneToEvadeProsecution)
          deathCausedByLackOfRescueAfterFlight := .negated
          carriedAwayHidOrAbandonedVictim := .negated
          hidingCausedDeath := .negated
          hidingCausedSevereDisability := .negated } =
        (.established, some (.art133Tier2FlightOrEgregious, ⟨.threeToSevenYearsFixedTerm, .noFine⟩))) := by
  constructor
  · intro r inj hr hinj
    rcases hr with rfl | rfl <;> rcases hinj with rfl | rfl <;> decide
  · intro a ha
    cases a <;> first | exact absurd rfl ha | decide

theorem art133Tier2Escalation_oneToThree_ratio_and_2x_fen_iff :
    -- 第4条“其他特别恶劣情节”全称充要刻画
    (∀ (r : TrafficResponsibilityLevel) (d s loss : Nat),
      trafficArt4EspeciallyEgregiousSatisfied 60_000_000 r d s loss = true ↔
        (((r = .fullResponsibility ∨ r = .primaryResponsibility) ∧
          (2 ≤ d ∨ 5 ≤ s ∨ 60_000_000 ≤ loss)) ∨
         (r = .equalResponsibility ∧ 6 ≤ d))) ∧
    -- 精确 1 : 3 责任死亡人数比（第一档 全主责 1 死 : 同责 3 死；第二档 全主责 2 死 : 同责 6 死）与 2 倍财产损失比（30万 -> 60万）
    3 * 1 = 3 ∧
    3 * 2 = 6 ∧
    2 * 30_000_000 = 60_000_000 ∧
    trafficArt4EspeciallyEgregiousSatisfied 60_000_000 .fullResponsibility 1 4 59_999_999 = false ∧
    trafficArt4EspeciallyEgregiousSatisfied 60_000_000 .fullResponsibility 2 0 0 = true ∧
    trafficArt4EspeciallyEgregiousSatisfied 60_000_000 .primaryResponsibility 0 5 0 = true ∧
    trafficArt4EspeciallyEgregiousSatisfied 60_000_000 .primaryResponsibility 0 0 60_000_000 = true ∧
    trafficArt4EspeciallyEgregiousSatisfied 60_000_000 .equalResponsibility 5 10 100_000_000 = false ∧
    trafficArt4EspeciallyEgregiousSatisfied 60_000_000 .equalResponsibility 6 0 0 = true ∧
    trafficArt4EspeciallyEgregiousSatisfied 60_000_000 .secondaryOrNoResponsibility 10 10 100_000_000 = false := by
  refine ⟨?_, rfl, rfl, rfl, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩
  intro r d s loss
  cases r <;>
    simp [trafficArt4EspeciallyEgregiousSatisfied, trafficIsFullOrPrimary, Bool.or_eq_true, or_assoc]

theorem art133LocalLossThresholds_bounds_and_monotonicity (t1 t2 : Nat) :
    (trafficLocalLossThresholdsValid.expected (t1, t2) = true ↔
      30_000_000 ≤ t1 ∧ t1 ≤ 60_000_000 ∧ 60_000_000 ≤ t2 ∧ t2 ≤ 100_000_000) ∧
    trafficLocalLossThresholdsValid.expected (29_999_999, 60_000_000) = false ∧
    trafficLocalLossThresholdsValid.expected (30_000_000, 60_000_000) = true ∧
    trafficLocalLossThresholdsValid.expected (60_000_000, 60_000_000) = true ∧
    trafficLocalLossThresholdsValid.expected (60_000_001, 60_000_000) = false ∧
    trafficLocalLossThresholdsValid.expected (30_000_000, 59_999_999) = false ∧
    trafficLocalLossThresholdsValid.expected (60_000_000, 100_000_000) = true ∧
    trafficLocalLossThresholdsValid.expected (60_000_000, 100_000_001) = false ∧
    (trafficLocalLossThresholdsValid.expected (t1, t2) = true → t1 ≤ t2) := by
  refine ⟨?_, by decide, by decide, by decide, by decide, by decide, by decide, by decide, ?_⟩
  · simp [trafficLocalLossThresholdsValid]
  · simp [trafficLocalLossThresholdsValid]
    omega

theorem art133Tier3DeathByFlight_causalRescue_vs_instantDeathFlight :
    -- 1. 撞伤后为逃避法律追究逃跑，致使被害人因得不到救助而死亡（第5条第1款因果确立） -> 第三档 84..180 个月（7..15 年）
    evaluateArt133TrafficAccident.expected
      { inPublicTrafficScope := .established
        violatedTrafficRegulation := .established
        responsibility := .fullResponsibility
        deaths := 1
        seriousInjuries := 0
        uncompensatedDirectLossFen := 0
        aggravator := fun x => decide (x = .fleeingSceneToEvadeProsecution)
        deathCausedByLackOfRescueAfterFlight := .established
        carriedAwayHidOrAbandonedVictim := .negated
        hidingCausedDeath := .negated
        hidingCausedSevereDisability := .negated } =
      (.established, some (.art133Tier3DeathByFlight, ⟨.sevenToFifteenYearsFixedTerm, .noFine⟩)) ∧
    -- 2. 被害人当场死亡后肇事人方才逃逸（逃逸与死亡无失救因果：`deathCausedByLackOfRescueAfterFlight = .negated`） -> 留守第二档 36..84 个月，绝不误入第三档！
    evaluateArt133TrafficAccident.expected
      { inPublicTrafficScope := .established
        violatedTrafficRegulation := .established
        responsibility := .fullResponsibility
        deaths := 1
        seriousInjuries := 0
        uncompensatedDirectLossFen := 0
        aggravator := fun x => decide (x = .fleeingSceneToEvadeProsecution)
        deathCausedByLackOfRescueAfterFlight := .negated
        carriedAwayHidOrAbandonedVictim := .negated
        hidingCausedDeath := .negated
        hidingCausedSevereDisability := .negated } =
      (.established, some (.art133Tier2FlightOrEgregious, ⟨.threeToSevenYearsFixedTerm, .noFine⟩)) ∧
    -- 3. 失救因果鉴定尚待核定时（`.undetermined`） -> 确证犯罪成立但保持刑档未决 `none`，绝不静默坍缩
    evaluateArt133TrafficAccident.expected
      { inPublicTrafficScope := .established
        violatedTrafficRegulation := .established
        responsibility := .fullResponsibility
        deaths := 1
        seriousInjuries := 0
        uncompensatedDirectLossFen := 0
        aggravator := fun x => decide (x = .fleeingSceneToEvadeProsecution)
        deathCausedByLackOfRescueAfterFlight := .undetermined
        carriedAwayHidOrAbandonedVictim := .negated
        hidingCausedDeath := .negated
        hidingCausedSevereDisability := .negated } = (.established, none) := by
  decide

theorem art133Accomplice_art5Para2_vs_art7_passenger_asymmetry (f : TrafficInstigationFacts) :
    -- 第5条第2款事后指使逃逸致失救死亡共犯涵盖全部四类角色（含乘车人）
    ((evaluateTrafficInstigatorLiability.expected f).1 = .established ↔
      f.instigatedPostAccidentFlight = .established ∧
      f.flightCausedDeathForLackOfRescue = .established) ∧
    -- 第7条事前指使、强令他人违章驾驶入罪仅涵盖前三类管理/所有/承包主体，严格排除普通乘车人
    ((evaluateTrafficInstigatorLiability.expected f).2 = .established ↔
      f.role ≠ .passenger ∧
      f.orderedPreAccidentRuleViolation = .established ∧
      f.causedArt2MajorTrafficAccident = .established) ∧
    evaluateTrafficInstigatorLiability.expected
      ⟨.passenger, .established, .established, .established, .established⟩ =
      (.established, .negated) ∧
    evaluateTrafficInstigatorLiability.expected
      ⟨.unitSupervisor, .negated, .negated, .established, .established⟩ =
      (.negated, .established) ∧
    evaluateTrafficInstigatorLiability.expected
      ⟨.vehicleOwner, .negated, .negated, .established, .established⟩ =
      (.negated, .established) ∧
    evaluateTrafficInstigatorLiability.expected
      ⟨.vehicleContractor, .negated, .negated, .established, .established⟩ =
      (.negated, .established) := by
  refine ⟨?_, ?_, by decide, by decide, by decide, by decide⟩
  · rcases f with ⟨role, postF, deathC, preO, majA⟩
    cases role <;> cases postF <;> cases deathC <;> cases preO <;> cases majA <;> decide
  · rcases f with ⟨role, postF, deathC, preO, majA⟩
    cases role <;> cases postF <;> cases deathC <;> cases preO <;> cases majA <;> decide

theorem art133PublicTrafficScope_gate_and_outside_routing_iff :
    -- 《法释〔2000〕33号》第8条第2款：公共交通管理范围外致人伤亡或重大财产损失的，不以第133条各档定罪，分流至第134、135、233条等规定
    evaluateArt133TrafficAccident.expected
      { inPublicTrafficScope := .negated
        violatedTrafficRegulation := .established
        responsibility := .fullResponsibility
        deaths := 1
        seriousInjuries := 0
        uncompensatedDirectLossFen := 0
        aggravator := fun _ => false
        deathCausedByLackOfRescueAfterFlight := .negated
        carriedAwayHidOrAbandonedVictim := .negated
        hidingCausedDeath := .negated
        hidingCausedSevereDisability := .negated } =
      (.established,
       some (.outsidePublicTrafficStatutoryRoute, ⟨.upToThreeYearsOrDetention, .noFine⟩)) ∧
    evaluateArt133TrafficAccident.expected
      { inPublicTrafficScope := .negated
        violatedTrafficRegulation := .established
        responsibility := .fullResponsibility
        deaths := 0
        seriousInjuries := 0
        uncompensatedDirectLossFen := 29_999_999
        aggravator := fun _ => false
        deathCausedByLackOfRescueAfterFlight := .negated
        carriedAwayHidOrAbandonedVictim := .negated
        hidingCausedDeath := .negated
        hidingCausedSevereDisability := .negated } = (.negated, none) ∧
    evaluateArt133TrafficAccident.expected
      { inPublicTrafficScope := .undetermined
        violatedTrafficRegulation := .established
        responsibility := .fullResponsibility
        deaths := 1
        seriousInjuries := 0
        uncompensatedDirectLossFen := 0
        aggravator := fun _ => false
        deathCausedByLackOfRescueAfterFlight := .negated
        carriedAwayHidOrAbandonedVictim := .negated
        hidingCausedDeath := .negated
        hidingCausedSevereDisability := .negated } = (.undetermined, none) := by
  decide

theorem art6HidingVictim_converts_to_art232Homicide_iff (f : TrafficAccidentFacts) :
    ((evaluateArt133TrafficAccident.expected f =
        (.established,
         some (.art232IntentionalHomicide, ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩))) ↔
      (f.violatedTrafficRegulation = .established ∧
       f.inPublicTrafficScope = .established ∧
       f.carriedAwayHidOrAbandonedVictim = .established ∧
       f.hidingCausedDeath = .established)) ∧
    evaluateArt232Homicide.expected (.established, .negated) =
      (.established, some ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩) ∧
    evaluateArt232Homicide.expected (.established, .established) =
      (.established, some ⟨.threeToTenYearsFixedTerm, .noFine⟩) ∧
    evaluateArt232Homicide.expected (.established, .undetermined) = (.established, none) ∧
    evaluateArt232Homicide.expected (.negated, .negated) = (.negated, none) ∧
    evaluateArt232Homicide.expected (.undetermined, .negated) = (.undetermined, none) := by
  refine ⟨?_, rfl, rfl, rfl, rfl, rfl⟩
  rcases f with ⟨pub, viol, resp, d, s, loss, t1, t2, agg, lackD, hid, hidD, hidS⟩
  dsimp only [evaluateArt133TrafficAccident]
  cases viol <;> cases pub <;> cases hid <;> cases hidD <;> cases hidS <;> cases lackD <;>
    repeat' (first | simp | split)

theorem art6HidingVictim_severeDisability_converts_to_art234Para2_iff (f : TrafficAccidentFacts) :
    ((evaluateArt133TrafficAccident.expected f =
        (.established,
         some (.art234Para2IntentionalInjury, ⟨.threeToTenYearsFixedTerm, .noFine⟩))) ↔
      (f.violatedTrafficRegulation = .established ∧
       f.inPublicTrafficScope = .established ∧
       f.carriedAwayHidOrAbandonedVictim = .established ∧
       f.hidingCausedDeath = .negated ∧
       f.hidingCausedSevereDisability = .established)) ∧
    evaluateArt234IntentionalInjury.expected (.established, .minorBodilyInjury) =
      (.established, some ⟨.upToThreeYearsDetentionOrSurveillance, .noFine⟩) ∧
    evaluateArt234IntentionalInjury.expected (.established, .ordinarySeriousInjury) =
      (.established, some ⟨.threeToTenYearsFixedTerm, .noFine⟩) ∧
    evaluateArt234IntentionalInjury.expected (.established, .deathOrExtremeCrueltySevereDisability) =
      (.established, some ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩) ∧
    evaluateArt234IntentionalInjury.expected (.negated, .ordinarySeriousInjury) = (.negated, none) ∧
    evaluateArt234IntentionalInjury.expected (.undetermined, .ordinarySeriousInjury) = (.undetermined, none) := by
  refine ⟨?_, rfl, rfl, rfl, rfl, rfl⟩
  rcases f with ⟨pub, viol, resp, d, s, loss, t1, t2, agg, lackD, hid, hidD, hidS⟩
  dsimp only [evaluateArt133TrafficAccident]
  cases viol <;> cases pub <;> cases hid <;> cases hidD <;> cases hidS <;> cases lackD <;>
    repeat' (first | simp | split)

/-! ## 四、第133条之二妨害安全驾驶罪：乘客暴力抢控、驾驶人员擅离职守互殴与择一重罪竞合 -/

/-- 《刑法》第133条之二第1款（乘客等对驾驶人员施暴或抢控操纵装置）与第2款（驾驶人员擅离职守互殴或殴打他人）四类行为形态。 -/
@[legal_model, legal_non_action] inductive ObstructingSafeDrivingMode where
  | passengerViolenceOnDriver
  | passengerGrabbingControls
  | driverLeavingPostMutualCombat
  | driverLeavingPostAssaultingOther
  deriving DecidableEq, Repr

@[legal_model] def obstructingSafeDrivingModes :
    LegalModel (List ObstructingSafeDrivingMode) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 133 2) "1"
        "对行驶中的公共交通工具的驾驶人员使用暴力或者抢控驾驶操纵装置，干扰公共交通工具正常行驶，危及公共安全的，处一年以下有期徒刑、拘役或者管制，并处或者单处罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 133 2) "2"
          "前款规定的驾驶人员在行驶的公共交通工具上擅离职守，与他人互殴或者殴打他人，危及公共安全的，依照前款的规定处罚。",
        .relatedProvision, "第2款将行驶中公共交通工具驾驶人员擅离职守互殴或者殴打他人并危及公共安全纳入同一法定刑评价。"⟩]
     methods := [.literal, .systematic]
     conclusion := "妨害安全驾驶罪对称规制对驾驶人员使用暴力、抢控驾驶操纵装置，以及驾驶人员擅离职守与他人互殴、殴打他人四类行为。"
     scopeNote := "四类行为均须发生在行驶中的公共交通工具上并危及公共安全。" },
   [.passengerViolenceOnDriver,
    .passengerGrabbingControls,
    .driverLeavingPostMutualCombat,
    .driverLeavingPostAssaultingOther]⟩

@[legal_model] def obstructingSafeDrivingModeTerms :
    LegalModel.EnumerationMapping obstructingSafeDrivingModes :=
  { entries := [
      ("使用暴力", [.passengerViolenceOnDriver]),
      ("抢控驾驶操纵装置", [.passengerGrabbingControls]),
      ("擅离职守，与他人互殴", [.driverLeavingPostMutualCombat]),
      ("殴打他人", [.driverLeavingPostAssaultingOther])] }

/-- 《刑法》第133条之二第3款竞合处断结果：维持第133条之二妨害安全驾驶罪，或择一适用处罚较重的其他犯罪规定。 -/
@[legal_model, legal_non_action] inductive Art133_2CompetitionWinner where
  | retainArt133_2ObstructingSafeDriving
  | applyHeavierCompetingOffence
  deriving DecidableEq, Repr

@[legal_model] def art133_2CompetitionWinners :
    LegalModel (List Art133_2CompetitionWinner) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 133 2) "3"
        "有前两款行为，同时构成其他犯罪的，依照处罚较重的规定定罪处罚。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 133 2) "1"
          "对行驶中的公共交通工具的驾驶人员使用暴力或者抢控驾驶操纵装置，干扰公共交通工具正常行驶，危及公共安全的，处一年以下有期徒刑、拘役或者管制，并处或者单处罚金。",
        .relatedProvision, "未同时构成处罚更重犯罪时，适用第133条之二第1款法定刑。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第133条之二第3款实行想象竞合与法条竞合下的择一重罪处断。"
     scopeNote := "常见重罪竞合对象包括第114条、第115条以危险方法危害公共安全罪及第234条故意伤害罪。" },
   [.retainArt133_2ObstructingSafeDriving, .applyHeavierCompetingOffence]⟩

@[legal_model] def art133_2CompetitionWinnerTerms :
    LegalModel.EnumerationMapping art133_2CompetitionWinners :=
  { entries := [
      ("危及公共安全的", [.retainArt133_2ObstructingSafeDriving]),
      ("依照处罚较重的规定定罪处罚", [.applyHeavierCompetingOffence])] }

/-- 判定行为模式是否属于第1款乘客/他人干扰类（须额外核验“干扰公共交通工具正常行驶”要件）。 -/
@[legal_model] def isArt133_2Para1PassengerMode : ObstructingSafeDrivingMode → Bool
  | .passengerViolenceOnDriver => true
  | .passengerGrabbingControls => true
  | .driverLeavingPostMutualCombat => false
  | .driverLeavingPostAssaultingOther => false

/-- 比较竞争罪名法定刑幅度 `competing` 是否严格重于基准法定刑幅度 `base`：
先比最高自由刑序值（无期/死刑 `1000` > 任意有期上限），次比最低起刑月数，再比罚金刑权重。 -/
@[legal_model] def sentenceBandStrictlyHeavier
    (competing base : PublicSafetySentenceBand) : Bool :=
  let (loC, hiC?) := publicSafetyMonthBounds.expected competing.custodial
  let (loB, hiB?) := publicSafetyMonthBounds.expected base.custodial
  let ceilC := custodialCeilingOrder hiC?
  let ceilB := custodialCeilingOrder hiB?
  let fineC := fineModeWeight competing.fineMode
  let fineB := fineModeWeight base.fineMode
  decide (ceilB < ceilC ∨
          (ceilC = ceilB ∧ loB < loC) ∨
          (ceilC = ceilB ∧ loC = loB ∧ fineB < fineC))

/-- 第133条之二案件事实结构。 -/
@[legal_model] structure ObstructingSafeDrivingFacts where
  movingPublicTransportVehicle : FactStatus
  mode : ObstructingSafeDrivingMode
  conductCommitted : FactStatus
  interferedWithNormalDriving : FactStatus
  endangeredPublicSafety : FactStatus
  competingOffenceBand : Option PublicSafetySentenceBand := none

/-- 第133条之二第1款至第3款妨害安全驾驶罪及重罪竞合模型：
返回 `(妨害安全驾驶基础构成状态, Option (竞合胜出归属 × 最终适用法定刑幅度))`。 -/
@[legal_model] def evaluateArt133_2ObstructingSafeDriving :
    LegalModel (ObstructingSafeDrivingFacts → FactStatus × Option (Art133_2CompetitionWinner × PublicSafetySentenceBand)) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 133 2) "1"
        "对行驶中的公共交通工具的驾驶人员使用暴力或者抢控驾驶操纵装置，干扰公共交通工具正常行驶，危及公共安全的，处一年以下有期徒刑、拘役或者管制，并处或者单处罚金。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 133 2) "2"
          "前款规定的驾驶人员在行驶的公共交通工具上擅离职守，与他人互殴或者殴打他人，危及公共安全的，依照前款的规定处罚。",
        .relatedProvision, "第2款驾驶人员擅离职守互殴或殴打他人危及公共安全的，适用同一法定刑（0..12个月 + 并处或单处罚金）。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ (.inserted 133 2) "3"
          "有前两款行为，同时构成其他犯罪的，依照处罚较重的规定定罪处罚。",
        .relatedProvision, "同时构成第114条、第115条、第234条等更重犯罪的，择一重罪处断。"⟩]
     methods := [.literal, .systematic]
     conclusion := "在行驶中的公共交通工具上实施第1款（须干扰正常行驶）或第2款行为且危及公共安全的，基础法定刑为 0..12 个月并处或单处罚金；同时构成处罚更重犯罪的，依更重规定定罪处罚。"
     scopeNote := "停靠静止且未处于行驶状态的公共交通工具不满足“行驶中”构成要件。"
     externalFacts := ["公共交通工具是否处于行驶中、行为人模式与实施事实、是否干扰正常行驶、是否危及公共安全及同时构成之其他犯罪法定刑幅度。"] },
   fun f =>
     let baseBand : PublicSafetySentenceBand :=
       ⟨.upToOneYearDetentionOrSurveillance, .concurrentOrStandaloneFine⟩
     let baseStatus : FactStatus :=
       if isArt133_2Para1PassengerMode f.mode then
         FactStatus.all [
           f.movingPublicTransportVehicle,
           f.conductCommitted,
           f.interferedWithNormalDriving,
           f.endangeredPublicSafety]
       else
         FactStatus.all [
           f.movingPublicTransportVehicle,
           f.conductCommitted,
           f.endangeredPublicSafety]
     match baseStatus with
     | .established =>
       match f.competingOffenceBand with
       | none =>
         (.established, some (.retainArt133_2ObstructingSafeDriving, baseBand))
       | some compBand =>
         if sentenceBandStrictlyHeavier compBand baseBand then
           (.established, some (.applyHeavierCompetingOffence, compBand))
         else
           (.established, some (.retainArt133_2ObstructingSafeDriving, baseBand))
     | .negated => (.negated, none)
     | .undetermined => (.undetermined, none)⟩

theorem art133_2PassengerAndDriverModes_iff_and_movingVehicle_gate (f : ObstructingSafeDrivingFacts) :
    -- 1. 无其他犯罪竞合时，第1款（乘客暴力/抢控）与第2款（驾驶人员擅离职守互殴/殴打他人）的充要入罪条件
    (f.competingOffenceBand = none →
      ((evaluateArt133_2ObstructingSafeDriving.expected f =
          (.established,
           some (.retainArt133_2ObstructingSafeDriving,
                 ⟨.upToOneYearDetentionOrSurveillance, .concurrentOrStandaloneFine⟩))) ↔
        (f.movingPublicTransportVehicle = .established ∧
         f.conductCommitted = .established ∧
         f.endangeredPublicSafety = .established ∧
         (isArt133_2Para1PassengerMode f.mode = true →
           f.interferedWithNormalDriving = .established)))) ∧
    -- 2. 非行驶中的公共交通工具（`.negated`）一律排除第133条之二构成
    (f.movingPublicTransportVehicle = .negated →
      evaluateArt133_2ObstructingSafeDriving.expected f = (.negated, none)) := by
  constructor
  · intro hNone
    rcases f with ⟨mov, mode, act, interf, endang, comp⟩
    subst hNone
    cases mode <;> cases mov <;> cases act <;> cases interf <;> cases endang <;> decide
  · intro hNeg
    rcases f with ⟨mov, mode, act, interf, endang, comp⟩
    subst hNeg
    dsimp only [evaluateArt133_2ObstructingSafeDriving]
    cases mode <;> simp [isArt133_2Para1PassengerMode, FactStatus.all, FactStatus.and]

theorem art133_2Para3HeavierOffenceCompetition_escalates_to_art114_or_115 :
    -- 1. 同时构成第114条以危险方法危害公共安全罪（36..120个月）时，择一重罪升入 36..120 个月
    evaluateArt133_2ObstructingSafeDriving.expected
      { movingPublicTransportVehicle := .established
        mode := .passengerGrabbingControls
        conductCommitted := .established
        interferedWithNormalDriving := .established
        endangeredPublicSafety := .established
        competingOffenceBand := some ⟨.threeToTenYearsFixedTerm, .noFine⟩ } =
      (.established,
       some (.applyHeavierCompetingOffence, ⟨.threeToTenYearsFixedTerm, .noFine⟩)) ∧
    -- 2. 同时构成第115条第1款致人重伤死亡（120个月以上/无期/死刑）时，择一重罪升入最高档
    evaluateArt133_2ObstructingSafeDriving.expected
      { movingPublicTransportVehicle := .established
        mode := .driverLeavingPostMutualCombat
        conductCommitted := .established
        interferedWithNormalDriving := .negated
        endangeredPublicSafety := .established
        competingOffenceBand := some ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩ } =
      (.established,
       some (.applyHeavierCompetingOffence, ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩)) ∧
    -- 3. 同时构成第234条第1款故意伤害轻伤（0..36个月）时，上限 36 > 12 个月，亦择一重罪适用 0..36 个月；
    --    若竞合对象上限同样为 12 个月且无罚金（轻于第133条之二带罚金配置），则保留第133条之二
    sentenceBandStrictlyHeavier
      ⟨.upToThreeYearsDetentionOrSurveillance, .noFine⟩
      ⟨.upToOneYearDetentionOrSurveillance, .concurrentOrStandaloneFine⟩ = true ∧
    evaluateArt133_2ObstructingSafeDriving.expected
      { movingPublicTransportVehicle := .established
        mode := .driverLeavingPostAssaultingOther
        conductCommitted := .established
        interferedWithNormalDriving := .negated
        endangeredPublicSafety := .established
        competingOffenceBand := some ⟨.upToOneYearDetentionOrSurveillance, .noFine⟩ } =
      (.established,
       some (.retainArt133_2ObstructingSafeDriving,
             ⟨.upToOneYearDetentionOrSurveillance, .concurrentOrStandaloneFine⟩)) := by
  decide

/-! ## 五、第125条、第127条、第128条第1款枪支弹药爆炸物梯度 ×《法释〔2001〕15号》与《法释〔2018〕8号》反唯数量论校准 -/

/-- 《法释〔2001〕15号》第1条、第4条、第5条区分的三类枪支动力与制式类别。 -/
@[legal_model, legal_non_action] inductive FirearmPropulsionCategory where
  | militaryGun
  | gunpowderNonMilitaryGun
  | compressedGasNonMilitaryGun
  deriving DecidableEq, Repr

@[legal_model] def firearmPropulsionCategories :
    LegalModel (List FirearmPropulsionCategory) :=
  ⟨{ source := ⟨⟨.pending "fashi_2001_15"
        "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
        "2009-11-16", 1, "1"⟩,
        "个人或者单位非法制造、买卖、运输、邮寄、储存枪支、弹药、爆炸物，具有下列情形之一的，依照刑法第一百二十五条第一款的规定，以非法制造、买卖、运输、邮寄、储存枪支、弹药、爆炸物罪定罪处罚：\n（一）非法制造、买卖、运输、邮寄、储存军用枪支一支以上的；\n（二）非法制造、买卖、运输、邮寄、储存以火药为动力发射枪弹的非军用枪支一支以上或者以压缩气体等为动力的其他非军用枪支二支以上的；\n（三）非法制造、买卖、运输、邮寄、储存军用子弹十发以上、气枪铅弹五百发以上或者其他非军用子弹一百发以上的；\n（四）非法制造、买卖、运输、邮寄、储存手榴弹一枚以上的；\n（五）非法制造、买卖、运输、邮寄、储存爆炸装置的；\n（六）非法制造、买卖、运输、邮寄、储存炸药、发射药、黑火药一千克以上或者烟火药三千克以上、雷管三十枚以上或者导火索、导爆索三十米以上的；\n（七）具有生产爆炸物品资格的单位不按照规定的品种制造，或者具有销售、使用爆炸物品资格的单位超过限额买卖炸药、发射药、黑火药十千克以上或者烟火药三十千克以上、雷管三百枚以上或者导火索、导爆索三百米以上的；\n（八）多次非法制造、买卖、运输、邮寄、储存弹药、爆炸物的；\n（九）虽未达到上述最低数量标准，但具有造成严重后果等其他恶劣情节的。"⟩
     methods := [.literal]
     conclusion := "枪支定罪量刑按军用枪支、以火药为动力发射枪弹的非军用枪支、以压缩气体等为动力的其他非军用枪支三类设置阶梯数量标准。"
     scopeNote := "低比动能压缩气体枪支另受《法释〔2018〕8号》主客观综合评估规则约束。" },
   [.militaryGun, .gunpowderNonMilitaryGun, .compressedGasNonMilitaryGun]⟩

@[legal_model] def firearmPropulsionCategoryTerms :
    LegalModel.EnumerationMapping firearmPropulsionCategories :=
  { entries := [
      ("军用枪支", [.militaryGun]),
      ("以火药为动力发射枪弹", [.gunpowderNonMilitaryGun]),
      ("以压缩气体等为动力", [.compressedGasNonMilitaryGun])] }

/-- 《法释〔2001〕15号》第1条、第5条区分的四类弹药与手榴弹类别。 -/
@[legal_model, legal_non_action] inductive AmmunitionCategory where
  | militaryBullet
  | airGunLeadPellet
  | otherNonMilitaryBullet
  | handGrenade
  deriving DecidableEq, Repr

@[legal_model] def ammunitionCategories :
    LegalModel (List AmmunitionCategory) :=
  ⟨{ source := ⟨⟨.pending "fashi_2001_15"
        "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
        "2009-11-16", 5, "1"⟩,
        "具有下列情形之一的，依照刑法第一百二十八条第一款的规定，以非法持有、私藏枪支、弹药罪定罪处罚：\n（一）非法持有、私藏军用枪支一支的；\n（二）非法持有、私藏以火药为动力发射枪弹的非军用枪支一支或者以压缩气体等为动力的其他非军用枪支二支以上的；\n（三）非法持有、私藏军用子弹二十发以上，气枪铅弹一千发以上或者其他非军用子弹二百发以上的；\n（四）非法持有、私藏手榴弹一枚以上的；\n（五）非法持有、私藏的弹药造成人员伤亡、财产损失的。"⟩
     methods := [.literal]
     conclusion := "弹药核算按军用子弹、气枪铅弹、其他非军用子弹及手榴弹四类设定差异化起点与升档比例。"
     scopeNote := "气枪铅弹另受《法释〔2018〕8号》第二项综合评估规则约束。" },
   [.militaryBullet, .airGunLeadPellet, .otherNonMilitaryBullet, .handGrenade]⟩

@[legal_model] def ammunitionCategoryTerms :
    LegalModel.EnumerationMapping ammunitionCategories :=
  { entries := [
      ("军用子弹", [.militaryBullet]),
      ("气枪铅弹", [.airGunLeadPellet]),
      ("其他非军用子弹", [.otherNonMilitaryBullet]),
      ("手榴弹", [.handGrenade])] }

/-- 《法释〔2001〕15号》第8条界分的三类涉枪弹占有或存放法律定性：
第125条第1款“非法储存”与第128条第1款“非法持有”“私藏”。 -/
@[legal_model, legal_non_action] inductive CustodyOrPossessionNature where
  | art125IllegalStorage
  | art128IllegalPossession
  | art128SecretConcealment
  deriving DecidableEq, Repr

@[legal_model] def custodyOrPossessionNatures :
    LegalModel (List CustodyOrPossessionNature) :=
  ⟨{ source := ⟨⟨.pending "fashi_2001_15"
        "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
        "2009-11-16", 8, "1"⟩,
        "刑法第一百二十五条第一款规定的“非法储存”，是指明知是他人非法制造、买卖、运输、邮寄的枪支、弹药而为其存放的行为，或者非法存放爆炸物的行为。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2001_15"
          "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
          "2009-11-16", 8, "2"⟩,
          "刑法第一百二十八条第一款规定的“非法持有”，是指不符合配备、配置枪支、弹药条件的人员，违反枪支管理法律、法规的规定，擅自持有枪支、弹药的行为。"⟩,
        .relatedProvision, "第8条第2款界定不具备配备配置资格人员擅自持有枪支弹药为非法持有。"⟩,
       ⟨⟨⟨.pending "fashi_2001_15"
          "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
          "2009-11-16", 8, "3"⟩,
          "刑法第一百二十八条第一款规定的“私藏”，是指依法配备、配置枪支、弹药的人员，在配备、配置枪支、弹药的条件消除后，违反枪支管理法律、法规的规定，私自藏匿所配备、配置的枪支、弹药且拒不交出的行为。"⟩,
        .relatedProvision, "第8条第3款界定原依法配备配置人员在条件消除后私自藏匿拒不交出为私藏。"⟩]
     methods := [.literal, .systematic]
     conclusion := "明知系他人非法制造买卖运输邮寄之枪支弹药而代为存放或非法存放爆炸物的属第125条非法储存；无配备配置资格擅自持有属第128条非法持有；原具资格在条件消除后私自藏匿拒不交出属第128条私藏。"
     scopeNote := "非法储存起刑三年有期徒刑，显著重于非法持有、私藏的基础档（三年以下有期徒刑、拘役或者管制）。" },
   [.art125IllegalStorage, .art128IllegalPossession, .art128SecretConcealment]⟩

@[legal_model] def custodyOrPossessionNatureTerms :
    LegalModel.EnumerationMapping custodyOrPossessionNatures :=
  { entries := [
      ("非法储存", [.art125IllegalStorage]),
      ("非法持有", [.art128IllegalPossession]),
      ("私自藏匿", [.art128SecretConcealment])] }

/-- 《刑法》第127条第1款与第2款的三类非法获取枪支、弹药、爆炸物行为模式。 -/
@[legal_model, legal_non_action] inductive Art127AcquisitionModality where
  | ordinaryTheftOrSnatching
  | robberyOfWeapons
  | theftOrSnatchingFromStateMilitaryPoliceMilitia
  deriving DecidableEq, Repr

@[legal_model] def art127AcquisitionModalities :
    LegalModel (List Art127AcquisitionModality) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 127 "2"
        "抢劫枪支、弹药、爆炸物的，或者抢劫毒害性、放射性、传染病病原体等物质，危害公共安全的，或者盗窃、抢夺国家机关、军警人员、民兵的枪支、弹药、爆炸物的，处十年以上有期徒刑、无期徒刑或者死刑。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 127 "1"
          "盗窃、抢夺枪支、弹药、爆炸物的，或者盗窃、抢夺毒害性、放射性、传染病病原体等物质，危害公共安全的，处三年以上十年以下有期徒刑；情节严重的，处十年以上有期徒刑、无期徒刑或者死刑。",
        .relatedProvision, "普通对象盗窃、抢夺适用第1款 3..10 年与 10 年以上/无期/死刑双档。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第127条区分一般盗窃抢夺（第1款双档）与抢劫或针对特定公务武装主体枪支弹药爆炸物的盗窃抢夺（第2款直接适用十年以上有期徒刑、无期徒刑或者死刑）。"
     scopeNote := "依《法释〔2001〕15号》第4条第2款，即便在第1款下，盗窃、抢夺军用枪支或手榴弹亦直接属于“情节严重”。" },
   [.ordinaryTheftOrSnatching,
    .robberyOfWeapons,
    .theftOrSnatchingFromStateMilitaryPoliceMilitia]⟩

@[legal_model] def art127AcquisitionModalityTerms :
    LegalModel.EnumerationMapping art127AcquisitionModalities :=
  { entries := [
      ("盗窃、抢夺枪支", [.ordinaryTheftOrSnatching]),
      ("抢劫枪支、弹药、爆炸物", [.robberyOfWeapons]),
      ("军警人员、民兵的枪支", [.theftOrSnatchingFromStateMilitaryPoliceMilitia])] }

/-- 《法释〔2001〕15号》第9条正常生产生活需要涉爆炸物量刑从宽与排除规则的三类结论。 -/
@[legal_model, legal_non_action] inductive Art9ExplosiveLeniencyOutcome where
  | barredFromArt9Leniency
  | eligibleLenientAndNonSerious
  | eligibleExemptionFromPenalty
  deriving DecidableEq, Repr

@[legal_model] def art9ExplosiveLeniencyOutcomes :
    LegalModel (List Art9ExplosiveLeniencyOutcome) :=
  ⟨{ source := ⟨⟨.pending "fashi_2001_15"
        "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
        "2009-11-16", 9, "1"⟩,
        "因筑路、建房、打井、整修宅基地和土地等正常生产、生活需要，或者因从事合法的生产经营活动而非法制造、买卖、运输、邮寄、储存爆炸物，数量达到本解释第一条规定标准，没有造成严重社会危害，并确有悔改表现的，可依法从轻处罚；情节轻微的，可以免除处罚。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2001_15"
          "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
          "2009-11-16", 9, "2"⟩,
          "具有前款情形，数量虽达到本解释第二条规定标准的，也可以不认定为刑法第一百二十五条第一款规定的“情节严重”。"⟩,
        .relatedProvision, "第9条第2款允许在正常生产生活且无严重危害悔改情形下不认定为“情节严重”。"⟩,
       ⟨⟨⟨.pending "fashi_2001_15"
          "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
          "2009-11-16", 9, "3"⟩,
          "在公共场所、居民区等人员集中区域非法制造、买卖、运输、邮寄、储存爆炸物，或者因非法制造、买卖、运输、邮寄、储存爆炸物三年内受到两次以上行政处罚又实施上述行为，数量达到本解释规定标准的，不适用前两款量刑的规定。"⟩,
        .relatedProvision, "人员集中区域或三年内曾受两次以上行政处罚者排除适用第9条前两款从宽规定。"⟩]
     methods := [.literal, .systematic]
     conclusion := "正常生产生活用爆炸物未致严重危害且确有悔改的，若涉及人员集中区域或三年内受两次以上行政处罚则排除从宽；否则可从轻处罚并可不认定情节严重，情节轻微的可免除处罚。"
     scopeNote := "仅适用于爆炸物，不适用于枪支或军用弹药。" },
   [.barredFromArt9Leniency, .eligibleLenientAndNonSerious, .eligibleExemptionFromPenalty]⟩

@[legal_model] def art9ExplosiveLeniencyOutcomeTerms :
    LegalModel.EnumerationMapping art9ExplosiveLeniencyOutcomes :=
  { entries := [
      ("不适用前两款量刑的规定", [.barredFromArt9Leniency]),
      ("可依法从轻处罚", [.eligibleLenientAndNonSerious]),
      ("可以免除处罚", [.eligibleExemptionFromPenalty])] }

/-- 《法释〔2018〕8号》涵盖的两大涉压缩气体枪支与气枪铅弹罪名通道（第125条第1款制造买卖运输邮寄储存 vs 第128条第1款持有私藏）。 -/
@[legal_model, legal_non_action] inductive CompressedGasOffenceRoute where
  | art125ManufactureTradeTransportStorage
  | art128PossessionOrConcealment
  deriving DecidableEq, Repr

@[legal_model] def compressedGasOffenceRoutes :
    LegalModel (List CompressedGasOffenceRoute) :=
  ⟨{ source := ⟨⟨.pending "fashi_2018_8"
        "最高人民法院、最高人民检察院关于涉以压缩气体为动力的枪支、气枪铅弹刑事案件定罪量刑问题的批复",
        "2018-03-30", 1, "1"⟩,
        "一、对于非法制造、买卖、运输、邮寄、储存、持有、私藏、走私以压缩气体为动力且枪口比动能较低的枪支的行为，在决定是否追究刑事责任以及如何裁量刑罚时，不仅应当考虑涉案枪支的数量，而且应当充分考虑涉案枪支的外观、材质、发射物、购买场所和渠道、价格、用途、致伤力大小、是否易于通过改制提升致伤力，以及行为人的主观认知、动机目的、一贯表现、违法所得、是否规避调查等情节，综合评估社会危害性，坚持主客观相统一，确保罪责刑相适应。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2018_8"
          "最高人民法院、最高人民检察院关于涉以压缩气体为动力的枪支、气枪铅弹刑事案件定罪量刑问题的批复",
          "2018-03-30", 2, "1"⟩,
          "二、对于非法制造、买卖、运输、邮寄、储存、持有、私藏、走私气枪铅弹的行为，在决定是否追究刑事责任以及如何裁量刑罚时，应当综合考虑气枪铅弹的数量、用途以及行为人的动机目的、一贯表现、违法所得、是否规避调查等情节，综合评估社会危害性，确保罪责刑相适应。"⟩,
        .relatedProvision, "第二项对气枪铅弹同步确立综合评估社会危害性的定罪量刑要求。"⟩]
     methods := [.literal, .purposive]
     conclusion := "《法释〔2018〕8号》同时覆盖第125条第1款非法制造、买卖、运输、邮寄、储存通道与第128条第1款非法持有、私藏通道。"
     scopeNote := "走私武器弹药罪另依刑法第151条第1款规制。" },
   [.art125ManufactureTradeTransportStorage, .art128PossessionOrConcealment]⟩

@[legal_model] def compressedGasOffenceRouteTerms :
    LegalModel.EnumerationMapping compressedGasOffenceRoutes :=
  { entries := [
      ("非法制造、买卖、运输", [.art125ManufactureTradeTransportStorage]),
      ("持有、私藏", [.art128PossessionOrConcealment])] }

/-- 《法释〔2001〕15号》第7条枪支散件折算模型：
输入 `(整枪支数, 成套枪支散件套数, 非成套枪支散件件数)`，按 `1 套 = 1 支`、`每 30 件非成套散件 = 1 支` 折算有效枪支总数。 -/
@[legal_model] def convertGunPartsToWholeGuns :
    LegalModel (Nat → Nat → Nat → Nat) :=
  ⟨{ source := ⟨⟨.pending "fashi_2001_15"
        "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
        "2009-11-16", 7, "1"⟩,
        "非法制造、买卖、运输、邮寄、储存、盗窃、抢夺、持有、私藏、携带成套枪支散件的，以相应数量的枪支计；非成套枪支散件以每三十件为一成套枪支散件计。"⟩
     methods := [.literal]
     conclusion := "成套枪支散件按 1:1 计入相应枪支数量，非成套枪支散件按每满 30 件折算为 1 套（1 支）枪支。"
     scopeNote := "不足 30 件的非成套散件余数不进位折算整枪，但若造成严重后果等恶劣情节仍可依兜底条款评价。" },
   fun wholeGuns completeSets looseParts =>
     wholeGuns + completeSets + looseParts / 30⟩

/-- 《法释〔2001〕15号》第1条第1款第（一）至（三）项枪支与子弹无截断整数加权折算（基准入罪阈值 `1_000` 点，第2条第1款第（一）项五倍“情节严重”阈值 `5_000` 点）：
军用枪 `1000` 点/支（1支入罪、5支严重）、火药非军用枪 `1000` 点/支（1支入罪、5支严重）、压缩气体非军用枪 `500` 点/支（2支入罪、10支严重）、
军用子弹 `100` 点/发（10发入罪、50发严重）、气枪铅弹 `2` 点/发（500发入罪、2500发严重）、其他非军用子弹 `10` 点/发（100发入罪、500发严重）。 -/
@[legal_model] def art125GunAmmoWeightedPoints
    (militaryGuns gunpowderNonMilitaryGuns compressedGasNonMilitaryGuns
     militaryBullets airGunLeadPellets otherNonMilitaryBullets : Nat) : Nat :=
  1000 * militaryGuns +
  1000 * gunpowderNonMilitaryGuns +
  500 * compressedGasNonMilitaryGuns +
  100 * militaryBullets +
  2 * airGunLeadPellets +
  10 * otherNonMilitaryBullets

/-- 《法释〔2001〕15号》第1条第1款第（六）项爆炸物无截断整数加权折算（基准入罪阈值 `3_000` 点，第2条第1款第（一）项五倍“情节严重”阈值 `15_000` 点）：
炸药/发射药/黑火药 `3` 点/克（1000克入罪、5000克严重）、烟火药 `1` 点/克（3000克入罪、15000克严重）、
雷管 `100` 点/枚（30枚入罪、150枚严重）、导火索/导爆索 `100` 点/米（30米入罪、150米严重）。 -/
@[legal_model] def art125ExplosiveWeightedPoints
    (highExplosivesGrams pyrotechnicPowderGrams detonators fuseMeters : Nat) : Nat :=
  3 * highExplosivesGrams +
  pyrotechnicPowderGrams +
  100 * detonators +
  100 * fuseMeters

/-- 《法释〔2001〕15号》第8条存放/持有/私藏定性事实结构。 -/
@[legal_model] structure WeaponCustodyNatureFacts where
  storingExplosivesIllegally : Bool
  storingGunsAmmoKnowingOthersIllegalTrafficking : Bool
  previouslyLawfullyEquippedOrAllocated : Bool
  allocationConditionCeasedAndRefusedSurrender : Bool
  ineligiblePersonPossessingWithoutAuthorization : Bool

/-- 《法释〔2001〕15号》第8条“非法储存” vs “非法持有” vs “私藏”界分模型。 -/
@[legal_model] def classifyCustodyOrPossession :
    LegalModel (WeaponCustodyNatureFacts → Option CustodyOrPossessionNature) :=
  ⟨{ source := ⟨⟨.pending "fashi_2001_15"
        "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
        "2009-11-16", 8, "1"⟩,
        "刑法第一百二十五条第一款规定的“非法储存”，是指明知是他人非法制造、买卖、运输、邮寄的枪支、弹药而为其存放的行为，或者非法存放爆炸物的行为。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2001_15"
          "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
          "2009-11-16", 8, "2"⟩,
          "刑法第一百二十八条第一款规定的“非法持有”，是指不符合配备、配置枪支、弹药条件的人员，违反枪支管理法律、法规的规定，擅自持有枪支、弹药的行为。"⟩,
        .relatedProvision, "不符配备配置条件擅自持有归入第128条第1款非法持有。"⟩,
       ⟨⟨⟨.pending "fashi_2001_15"
          "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
          "2009-11-16", 8, "3"⟩,
          "刑法第一百二十八条第一款规定的“私藏”，是指依法配备、配置枪支、弹药的人员，在配备、配置枪支、弹药的条件消除后，违反枪支管理法律、法规的规定，私自藏匿所配备、配置的枪支、弹药且拒不交出的行为。"⟩,
        .relatedProvision, "原依法配备配置人员在条件消除后私自藏匿且拒不交出归入第128条第1款私藏。"⟩]
     methods := [.literal, .systematic]
     conclusion := "非法存放爆炸物或明知他人非法制造买卖运输邮寄枪支弹药而代为存放的定性为第125条非法储存；原依法配备配置人员条件消除后拒不交出的定性为私藏；无资格人员擅自持有的定性为非法持有。"
     scopeNote := "第128条第1款对象仅限枪支、弹药，不含爆炸物；非法存放爆炸物直接归入第125条第1款非法储存爆炸物罪。" },
   fun f =>
     if f.storingExplosivesIllegally || f.storingGunsAmmoKnowingOthersIllegalTrafficking then
       some .art125IllegalStorage
     else if f.previouslyLawfullyEquippedOrAllocated && f.allocationConditionCeasedAndRefusedSurrender then
       some .art128SecretConcealment
     else if !f.previouslyLawfullyEquippedOrAllocated && f.ineligiblePersonPossessingWithoutAuthorization then
       some .art128IllegalPossession
     else
       none⟩

/-- 第125条第1款、第3款 ×《法释〔2001〕15号》第1条、第2条案件事实结构。 -/
@[legal_model] structure Art125WeaponFacts where
  actOrBrokerageCommitted : FactStatus
  isBrokerIntroducingSale : Bool := false
  isUnitOffender : Bool := false
  militaryGuns : Nat := 0
  gunpowderNonMilitaryGuns : Nat := 0
  compressedGasNonMilitaryGuns : Nat := 0
  militaryBullets : Nat := 0
  airGunLeadPellets : Nat := 0
  otherNonMilitaryBullets : Nat := 0
  handGrenades : Nat := 0
  explosiveDevices : Nat := 0
  explosiveDeviceSevereHazard : Bool := false
  highExplosivesGrams : Nat := 0
  pyrotechnicPowderGrams : Nat := 0
  detonators : Nat := 0
  fuseMeters : Nat := 0
  repeatedAmmoOrExplosives : Bool := false
  otherSevereConsequences : Bool := false

/-- 第125条第1款、第3款 ×《法释〔2001〕15号》第1条（含第2款介绍买卖共犯）、第2条定罪量刑模型：
返回 `(犯罪成立状态, Option 责任人/自然人法定刑幅度, 是否同时触发介绍买卖共犯归责)`。
单位犯罪（`isUnitOffender = true`）时，`PublicSafetySentenceBand.fineMode` 标记为 `.unitDualFine`（对单位判处罚金，并对直接负责的主管人员和其他直接责任人员依第1款主刑处罚）。 -/
@[legal_model] def evaluateArt125WeaponsAndExplosives :
    LegalModel (Art125WeaponFacts → FactStatus × Option PublicSafetySentenceBand × Bool) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 125 "1"
        "非法制造、买卖、运输、邮寄、储存枪支、弹药、爆炸物的，处三年以上十年以下有期徒刑；情节严重的，处十年以上有期徒刑、无期徒刑或者死刑。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 125 "3"
          "单位犯前两款罪的，对单位判处罚金，并对其直接负责的主管人员和其他直接责任人员，依照第一款的规定处罚。",
        .relatedProvision, "第3款规定单位犯本罪实行对单位判处罚金、对直接责任人员依第1款定罪处罚的双罚制。"⟩,
       ⟨⟨⟨.pending "fashi_2001_15"
          "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
          "2009-11-16", 1, "1"⟩,
          "个人或者单位非法制造、买卖、运输、邮寄、储存枪支、弹药、爆炸物，具有下列情形之一的，依照刑法第一百二十五条第一款的规定，以非法制造、买卖、运输、邮寄、储存枪支、弹药、爆炸物罪定罪处罚：\n（一）非法制造、买卖、运输、邮寄、储存军用枪支一支以上的；\n（二）非法制造、买卖、运输、邮寄、储存以火药为动力发射枪弹的非军用枪支一支以上或者以压缩气体等为动力的其他非军用枪支二支以上的；\n（三）非法制造、买卖、运输、邮寄、储存军用子弹十发以上、气枪铅弹五百发以上或者其他非军用子弹一百发以上的；\n（四）非法制造、买卖、运输、邮寄、储存手榴弹一枚以上的；\n（五）非法制造、买卖、运输、邮寄、储存爆炸装置的；\n（六）非法制造、买卖、运输、邮寄、储存炸药、发射药、黑火药一千克以上或者烟火药三千克以上、雷管三十枚以上或者导火索、导爆索三十米以上的；\n（七）具有生产爆炸物品资格的单位不按照规定的品种制造，或者具有销售、使用爆炸物品资格的单位超过限额买卖炸药、发射药、黑火药十千克以上或者烟火药三十千克以上、雷管三百枚以上或者导火索、导爆索三百米以上的；\n（八）多次非法制造、买卖、运输、邮寄、储存弹药、爆炸物的；\n（九）虽未达到上述最低数量标准，但具有造成严重后果等其他恶劣情节的。"⟩,
        .authoritativeInterpretation, "第1条第1款确立第125条第1款基础入罪标准。"⟩,
       ⟨⟨⟨.pending "fashi_2001_15"
          "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
          "2009-11-16", 1, "2"⟩,
          "介绍买卖枪支、弹药、爆炸物的，以买卖枪支、弹药、爆炸物罪的共犯论处。"⟩,
        .authoritativeInterpretation, "第1条第2款规定介绍买卖枪支弹药爆炸物以买卖枪支弹药爆炸物罪共犯论处。"⟩,
       ⟨⟨⟨.pending "fashi_2001_15"
          "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
          "2009-11-16", 2, "1"⟩,
          "非法制造、买卖、运输、邮寄、储存枪支、弹药、爆炸物，具有下列情形之一的，属于刑法第一百二十五条第一款规定的“情节严重”：\n（一）非法制造、买卖、运输、邮寄、储存枪支、弹药、爆炸物的数量达到本解释第一条第（一）、（二）、（三）、（六）、（七）项规定的最低数量标准五倍以上的；\n（二）非法制造、买卖、运输、邮寄、储存手榴弹三枚以上的；\n（三）非法制造、买卖、运输、邮寄、储存爆炸装置，危害严重的；\n（四）达到本解释第一条规定的最低数量标准，并具有造成严重后果等其他恶劣情节的。"⟩,
        .authoritativeInterpretation, "第2条确立五倍数量升档、手榴弹三枚升档及爆炸装置危害严重等“情节严重”标准。"⟩]
     methods := [.literal, .systematic]
     conclusion := "达到枪弹 1_000 点、手榴弹 1 枚、爆炸装置 1 件、爆炸物 3_000 点、多次弹药爆炸物或恶劣情节之一的入基础档（36..120个月）；达到枪弹 5_000 点、爆炸物 15_000 点、手榴弹 3 枚、爆炸装置危害严重或达标兼有恶劣情节的升入情节严重档（120个月以上/无期/死刑）；单位犯本罪实行双罚，介绍买卖以共犯论。"
     scopeNote := "低比动能压缩气体枪支与气枪铅弹的实质校准另见 `evaluateCompressedGasCalibrated2018`。"
     externalFacts := ["行为或介绍买卖事实、自然人或单位主体、各类枪支弹药手榴弹爆炸装置及爆炸物数量、是否多次及是否造成严重后果。"] },
   fun f =>
     let gunAmmoPts := art125GunAmmoWeightedPoints
       f.militaryGuns f.gunpowderNonMilitaryGuns f.compressedGasNonMilitaryGuns
       f.militaryBullets f.airGunLeadPellets f.otherNonMilitaryBullets
     let expPts := art125ExplosiveWeightedPoints
       f.highExplosivesGrams f.pyrotechnicPowderGrams f.detonators f.fuseMeters
     let minQtyReached : Bool :=
       decide (1_000 ≤ gunAmmoPts) ||
       decide (1 ≤ f.handGrenades) ||
       decide (1 ≤ f.explosiveDevices) ||
       decide (3_000 ≤ expPts) ||
       f.repeatedAmmoOrExplosives
     let basicTriggered : Bool := minQtyReached || f.otherSevereConsequences
     let seriousTriggered : Bool :=
       decide (5_000 ≤ gunAmmoPts) ||
       decide (15_000 ≤ expPts) ||
       decide (3 ≤ f.handGrenades) ||
       (decide (1 ≤ f.explosiveDevices) && f.explosiveDeviceSevereHazard) ||
       (minQtyReached && f.otherSevereConsequences)
     let fine : PublicSafetyFineMode :=
       if f.isUnitOffender then .unitDualFine else .noFine
     match f.actOrBrokerageCommitted with
     | .negated => (.negated, none, false)
     | .undetermined =>
       if basicTriggered then (.undetermined, none, false) else (.negated, none, false)
     | .established =>
       if !basicTriggered then
         (.negated, none, false)
       else if seriousTriggered then
         (.established, some ⟨.tenYearsOrMoreLifeOrDeath, fine⟩, f.isBrokerIntroducingSale)
       else
         (.established, some ⟨.threeToTenYearsFixedTerm, fine⟩, f.isBrokerIntroducingSale)⟩

/-- 《法释〔2001〕15号》第9条正常生产生活需要涉爆炸物量刑从宽及阻却“情节严重”核验事实结构。 -/
@[legal_model] structure Art9ExplosiveLeniencyFacts where
  forNormalProductionOrLivelihood : Bool
  noSevereSocialHarm : Bool
  genuineRepentance : Bool
  minorPlot : Bool
  inCrowdedPublicOrResidentialArea : Bool
  priorAdminPenaltiesInThreeYears : Nat
  reachedArt2SeriousQuantity : Bool

/-- 《法释〔2001〕15号》第9条第1至3款模型：
返回 `(第9条从宽/排除结论, 是否允许不认定为第125条第1款“情节严重”)`。 -/
@[legal_model] def evaluateArt9NormalLivelihoodExplosives :
    LegalModel (Art9ExplosiveLeniencyFacts → Art9ExplosiveLeniencyOutcome × Bool) :=
  ⟨{ source := ⟨⟨.pending "fashi_2001_15"
        "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
        "2009-11-16", 9, "1"⟩,
        "因筑路、建房、打井、整修宅基地和土地等正常生产、生活需要，或者因从事合法的生产经营活动而非法制造、买卖、运输、邮寄、储存爆炸物，数量达到本解释第一条规定标准，没有造成严重社会危害，并确有悔改表现的，可依法从轻处罚；情节轻微的，可以免除处罚。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2001_15"
          "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
          "2009-11-16", 9, "2"⟩,
          "具有前款情形，数量虽达到本解释第二条规定标准的，也可以不认定为刑法第一百二十五条第一款规定的“情节严重”。"⟩,
        .relatedProvision, "符合第1款条件时，虽达第2条五倍标准亦可不认定为“情节严重”。"⟩,
       ⟨⟨⟨.pending "fashi_2001_15"
          "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
          "2009-11-16", 9, "3"⟩,
          "在公共场所、居民区等人员集中区域非法制造、买卖、运输、邮寄、储存爆炸物，或者因非法制造、买卖、运输、邮寄、储存爆炸物三年内受到两次以上行政处罚又实施上述行为，数量达到本解释规定标准的，不适用前两款量刑的规定。"⟩,
        .relatedProvision, "人员集中区域或三年内两次以上行政处罚硬性阻断前两款从宽适用。"⟩]
     methods := [.literal, .systematic]
     conclusion := "须同时满足正常生产生活或合法经营需要、未致严重社会危害、确有悔改表现，且不存在人员集中区域作业或三年内两次以上同类行政处罚，方可从轻/免除处罚并在达第2条数量时允许不认定“情节严重”。"
     scopeNote := "“两次以上”含两次本数（`2 ≤ priorAdminPenaltiesInThreeYears`）。" },
   fun f =>
     let barred :=
       !f.forNormalProductionOrLivelihood ||
       !f.noSevereSocialHarm ||
       !f.genuineRepentance ||
       f.inCrowdedPublicOrResidentialArea ||
       decide (2 ≤ f.priorAdminPenaltiesInThreeYears)
     if barred then
       (.barredFromArt9Leniency, false)
     else if f.minorPlot then
       (.eligibleExemptionFromPenalty, f.reachedArt2SeriousQuantity)
     else
       (.eligibleLenientAndNonSerious, f.reachedArt2SeriousQuantity)⟩

/-- 第127条第1款、第2款 ×《法释〔2001〕15号》第4条盗窃、抢夺、抢劫枪支弹药爆炸物事实结构。 -/
@[legal_model] structure Art127WeaponFacts where
  modality : Art127AcquisitionModality
  actCommitted : FactStatus
  militaryGuns : Nat := 0
  gunpowderNonMilitaryGuns : Nat := 0
  compressedGasNonMilitaryGuns : Nat := 0
  militaryBullets : Nat := 0
  airGunLeadPellets : Nat := 0
  otherNonMilitaryBullets : Nat := 0
  handGrenades : Nat := 0
  explosiveDevices : Nat := 0
  explosiveDeviceSevereHazard : Bool := false
  highExplosivesGrams : Nat := 0
  pyrotechnicPowderGrams : Nat := 0
  detonators : Nat := 0
  fuseMeters : Nat := 0
  otherSevereConsequences : Bool := false

/-- 第127条第1款、第2款 ×《法释〔2001〕15号》第4条定罪量刑模型。 -/
@[legal_model] def evaluateArt127TheftSnatchingRobbery :
    LegalModel (Art127WeaponFacts → FactStatus × Option PublicSafetySentenceBand) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 127 "1"
        "盗窃、抢夺枪支、弹药、爆炸物的，或者盗窃、抢夺毒害性、放射性、传染病病原体等物质，危害公共安全的，处三年以上十年以下有期徒刑；情节严重的，处十年以上有期徒刑、无期徒刑或者死刑。"
     supporting := [
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 127 "2"
          "抢劫枪支、弹药、爆炸物的，或者抢劫毒害性、放射性、传染病病原体等物质，危害公共安全的，或者盗窃、抢夺国家机关、军警人员、民兵的枪支、弹药、爆炸物的，处十年以上有期徒刑、无期徒刑或者死刑。",
        .relatedProvision, "第2款对抢劫及针对国家机关、军警人员、民兵的盗窃抢夺直接配置 120 个月以上、无期徒刑或者死刑。"⟩,
       ⟨⟨⟨.pending "fashi_2001_15"
          "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
          "2009-11-16", 4, "1"⟩,
          "盗窃、抢夺枪支、弹药、爆炸物，具有下列情形之一的，依照刑法第一百二十七条第一款的规定，以盗窃、抢夺枪支、弹药、爆炸物罪定罪处罚：\n（一）盗窃、抢夺以火药为动力的发射枪弹非军用枪支一支以上或者以压缩气体等为动力的其他非军用枪支二支以上的；\n（二）盗窃、抢夺军用子弹十发以上、气枪铅弹五百发以上或者其他非军用子弹一百发以上的；\n（三）盗窃、抢夺爆炸装置的；\n（四）盗窃、抢夺炸药、发射药、黑火药一千克以上或者烟火药三千克以上、雷管三十枚以上或者导火索、导爆索三十米以上的；\n（五）虽未达到上述最低数量标准，但具有造成严重后果等其他恶劣情节的。"⟩,
        .authoritativeInterpretation, "第4条第1款确立第127条第1款基础档标准。"⟩,
       ⟨⟨⟨.pending "fashi_2001_15"
          "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
          "2009-11-16", 4, "2"⟩,
          "具有下列情形之一的，属于刑法第一百二十七条第一款规定的“情节严重”：\n（一）盗窃、抢夺枪支、弹药、爆炸物的数量达到本条第一款规定的最低数量标准五倍以上的；\n（二）盗窃、抢夺军用枪支的；\n（三）盗窃、抢夺手榴弹的；\n（四）盗窃、抢夺爆炸装置，危害严重的；\n（五）达到本条第一款规定的最低数量标准，并具有造成严重后果等其他恶劣情节的。"⟩,
        .authoritativeInterpretation, "第4条第2款规定盗窃抢夺军用枪支（1支即足）或手榴弹（1枚即足）直接升入“情节严重”。"⟩]
     methods := [.literal, .systematic]
     conclusion := "第127条第2款抢劫或盗窃抢夺国家机关、军警人员、民兵枪弹爆炸物一经实施即处 120 个月以上/无期/死刑；第1款一般盗窃抢夺在涉及军用枪支、手榴弹或达非军用枪弹/爆炸物五倍数量时亦直接处 120 个月以上/无期/死刑，基础档处 36..120 个月。"
     scopeNote := "第127条两款对自然人均无罚金附加刑。"
     externalFacts := ["获取行为类型（一般盗窃抢夺、抢劫、针对国家机关军警民兵盗窃抢夺）及涉案枪支弹药爆炸物明细。"] },
   fun f =>
     let nonMilGunAmmoPts := art125GunAmmoWeightedPoints
       0 f.gunpowderNonMilitaryGuns f.compressedGasNonMilitaryGuns
       f.militaryBullets f.airGunLeadPellets f.otherNonMilitaryBullets
     let expPts := art125ExplosiveWeightedPoints
       f.highExplosivesGrams f.pyrotechnicPowderGrams f.detonators f.fuseMeters
     let hasAnyTargetItem : Bool :=
       decide (1 ≤ f.militaryGuns) ||
       decide (1 ≤ f.handGrenades) ||
       decide (1 ≤ f.explosiveDevices) ||
       decide (0 < nonMilGunAmmoPts) ||
       decide (0 < expPts)
     match f.modality with
     | .robberyOfWeapons =>
       if !hasAnyTargetItem then (.negated, none)
       else match f.actCommitted with
         | .established => (.established, some ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩)
         | .negated => (.negated, none)
         | .undetermined => (.undetermined, none)
     | .theftOrSnatchingFromStateMilitaryPoliceMilitia =>
       if !hasAnyTargetItem then (.negated, none)
       else match f.actCommitted with
         | .established => (.established, some ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩)
         | .negated => (.negated, none)
         | .undetermined => (.undetermined, none)
     | .ordinaryTheftOrSnatching =>
       let minPara1Reached : Bool :=
         decide (1_000 ≤ nonMilGunAmmoPts) ||
         decide (1 ≤ f.explosiveDevices) ||
         decide (3_000 ≤ expPts)
       let directSerious : Bool :=
         decide (1 ≤ f.militaryGuns) ||
         decide (1 ≤ f.handGrenades) ||
         decide (5_000 ≤ nonMilGunAmmoPts) ||
         decide (15_000 ≤ expPts) ||
         (decide (1 ≤ f.explosiveDevices) && f.explosiveDeviceSevereHazard) ||
         (minPara1Reached && f.otherSevereConsequences)
       let basicTriggered : Bool := directSerious || minPara1Reached || f.otherSevereConsequences
       if !basicTriggered then (.negated, none)
       else match f.actCommitted with
         | .negated => (.negated, none)
         | .undetermined => (.undetermined, none)
         | .established =>
           if directSerious then
             (.established, some ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩)
           else
             (.established, some ⟨.threeToTenYearsFixedTerm, .noFine⟩)⟩

/-- 《法释〔2001〕15号》第5条第1款（第128条第1款基础档 `0..36` 个月）无截断整数加权折算（阈值 `1_000` 点）：
军用枪 `1000` 点/支（1支）、火药非军用枪 `1000` 点/支（1支）、压缩气体非军用枪 `500` 点/支（2支）、
军用子弹 `50` 点/发（20发，为第125条二倍）、气枪铅弹 `1` 点/发（1000发，为第125条二倍）、
其他非军用子弹 `5` 点/发（200发，为第125条二倍）、手榴弹 `1000` 点/枚（1枚）。 -/
@[legal_model] def art128BasicWeightedPoints
    (militaryGuns gunpowderNonMilitaryGuns compressedGasNonMilitaryGuns
     militaryBullets airGunLeadPellets otherNonMilitaryBullets handGrenades : Nat) : Nat :=
  1000 * militaryGuns +
  1000 * gunpowderNonMilitaryGuns +
  500 * compressedGasNonMilitaryGuns +
  50 * militaryBullets +
  airGunLeadPellets +
  5 * otherNonMilitaryBullets +
  1000 * handGrenades

/-- 《法释〔2001〕15号》第5条第2款（第128条第1款“情节严重”档 `36..84` 个月）无截断最小公倍数加权折算（阈值 `15_000` 点）：
军用枪 `7500` 点/支（2支）、火药非军用枪 `7500` 点/支（2支）、压缩气体非军用枪 `3000` 点/支（5支）、
军用子弹 `150` 点/发（100发）、气枪铅弹 `3` 点/发（5000发）、其他非军用子弹 `15` 点/发（1000发）、
手榴弹 `5000` 点/枚（3枚）。全部七项法定起点均精确整除 `15_000` 无余数。 -/
@[legal_model] def art128SeriousWeightedPoints
    (militaryGuns gunpowderNonMilitaryGuns compressedGasNonMilitaryGuns
     militaryBullets airGunLeadPellets otherNonMilitaryBullets handGrenades : Nat) : Nat :=
  7500 * militaryGuns +
  7500 * gunpowderNonMilitaryGuns +
  3000 * compressedGasNonMilitaryGuns +
  150 * militaryBullets +
  3 * airGunLeadPellets +
  15 * otherNonMilitaryBullets +
  5000 * handGrenades

/-- 第128条第1款 ×《法释〔2001〕15号》第5条非法持有、私藏枪支弹药案件事实结构。 -/
@[legal_model] structure Art128PossessionFacts where
  possessionOrConcealmentCommitted : FactStatus
  militaryGuns : Nat := 0
  gunpowderNonMilitaryGuns : Nat := 0
  compressedGasNonMilitaryGuns : Nat := 0
  militaryBullets : Nat := 0
  airGunLeadPellets : Nat := 0
  otherNonMilitaryBullets : Nat := 0
  handGrenades : Nat := 0
  ammoCausedCasualtyOrPropertyLoss : Bool := false
  otherSevereConsequences : Bool := false

/-- 第128条第1款 ×《法释〔2001〕15号》第5条非法持有、私藏枪支、弹药定罪量刑模型。 -/
@[legal_model] def evaluateArt128PossessionConcealment :
    LegalModel (Art128PossessionFacts → FactStatus × Option PublicSafetySentenceBand) :=
  ⟨{ source := .inEdition ⟨"cn_08_001", "2024-03-01"⟩ 128 "1"
        "违反枪支管理规定，非法持有、私藏枪支、弹药的，处三年以下有期徒刑、拘役或者管制；情节严重的，处三年以上七年以下有期徒刑。"
     supporting := [
       ⟨⟨⟨.pending "fashi_2001_15"
          "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
          "2009-11-16", 5, "1"⟩,
          "具有下列情形之一的，依照刑法第一百二十八条第一款的规定，以非法持有、私藏枪支、弹药罪定罪处罚：\n（一）非法持有、私藏军用枪支一支的；\n（二）非法持有、私藏以火药为动力发射枪弹的非军用枪支一支或者以压缩气体等为动力的其他非军用枪支二支以上的；\n（三）非法持有、私藏军用子弹二十发以上，气枪铅弹一千发以上或者其他非军用子弹二百发以上的；\n（四）非法持有、私藏手榴弹一枚以上的；\n（五）非法持有、私藏的弹药造成人员伤亡、财产损失的。"⟩,
        .authoritativeInterpretation, "第5条第1款将子弹入罪标准提高至第125条的二倍（20/1000/200发），枪支保持 1/1/2 支。"⟩,
       ⟨⟨⟨.pending "fashi_2001_15"
          "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
          "2009-11-16", 5, "2"⟩,
          "具有下列情形之一的，属于刑法第一百二十八条第一款规定的“情节严重”：\n（一）非法持有、私藏军用枪支二支以上的；\n（二）非法持有、私藏以火药为动力发射枪弹的非军用枪支二支以上或者以压缩气体等为动力的其他非军用枪支五支以上的；\n（三）非法持有、私藏军用子弹一百发以上，气枪铅弹五千发以上或者其他非军用子弹一千发以上的；\n（四）非法持有、私藏手榴弹三枚以上的；\n（五）达到本条第一款规定的最低数量标准，并具有造成严重后果等其他恶劣情节的。"⟩,
        .authoritativeInterpretation, "第5条第2款确立军用/火药枪 2 支、压缩气体枪 5 支、子弹五倍（100/5000/1000发）、手榴弹 3 枚的升档标准。"⟩]
     methods := [.literal, .systematic]
     conclusion := "非法持有、私藏枪支弹药达基础积分 1_000 点或弹药致人员伤亡财产损失的处 0..36 个月；达情节严重积分 15_000 点或达基础数量兼有恶劣情节的处 36..84 个月。"
     scopeNote := "低比动能压缩气体枪支与气枪铅弹持有、私藏另受《法释〔2018〕8号》实质校准约束。"
     externalFacts := ["持有或私藏枪支弹药事实、各类枪支子弹手榴弹数量、是否造成伤亡财产损失或其他恶劣情节。"] },
   fun f =>
     let basicPts := art128BasicWeightedPoints
       f.militaryGuns f.gunpowderNonMilitaryGuns f.compressedGasNonMilitaryGuns
       f.militaryBullets f.airGunLeadPellets f.otherNonMilitaryBullets f.handGrenades
     let seriousPts := art128SeriousWeightedPoints
       f.militaryGuns f.gunpowderNonMilitaryGuns f.compressedGasNonMilitaryGuns
       f.militaryBullets f.airGunLeadPellets f.otherNonMilitaryBullets f.handGrenades
     let minQtyReached := decide (1_000 ≤ basicPts)
     let basicTriggered := minQtyReached || f.ammoCausedCasualtyOrPropertyLoss
     let seriousTriggered := decide (15_000 ≤ seriousPts) || (minQtyReached && f.otherSevereConsequences)
     if !basicTriggered then (.negated, none)
     else match f.possessionOrConcealmentCommitted with
       | .negated => (.negated, none)
       | .undetermined => (.undetermined, none)
       | .established =>
         if seriousTriggered then
           (.established, some ⟨.threeToSevenYearsFixedTerm, .noFine⟩)
         else
           (.established, some ⟨.upToThreeYearsDetentionOrSurveillance, .noFine⟩)⟩

/-- 涉压缩气体枪支（区分高比动能与枪口比动能较低两类）及气枪铅弹定罪量刑对比事实结构：
显式将《法释〔2018〕8号》要求综合评估外观、材质、发射物、购买渠道、用途、致伤力、可改制性、主观认知与动机目的等得出的
“社会危害性是否值得科处刑罚”与“是否达到情节严重罪责程度”建模为三值 `FactStatus` 输入。 -/
@[legal_model] structure CompressedGasCaseFacts where
  route : CompressedGasOffenceRoute
  conductCommitted : FactStatus
  highEnergyCompressedGasGuns : Nat := 0
  lowEnergyCompressedGasGuns : Nat := 0
  airGunLeadPellets : Nat := 0
  comprehensiveHarmWarrantsCriminal : FactStatus
  comprehensiveHarmReachesSerious : FactStatus

/-- 对比基线一：脱离《法释〔2018〕8号》、仅按《法释〔2001〕15号》第1、2、5条数量指标机械定罪量刑的“唯数量论”读法。 -/
@[legal_model] def evaluateCompressedGasMechanicalCount :
    LegalModel (CompressedGasCaseFacts → FactStatus × Option PublicSafetySentenceBand) :=
  ⟨{ source := ⟨⟨.pending "fashi_2001_15"
        "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
        "2009-11-16", 1, "1"⟩,
        "个人或者单位非法制造、买卖、运输、邮寄、储存枪支、弹药、爆炸物，具有下列情形之一的，依照刑法第一百二十五条第一款的规定，以非法制造、买卖、运输、邮寄、储存枪支、弹药、爆炸物罪定罪处罚：\n（一）非法制造、买卖、运输、邮寄、储存军用枪支一支以上的；\n（二）非法制造、买卖、运输、邮寄、储存以火药为动力发射枪弹的非军用枪支一支以上或者以压缩气体等为动力的其他非军用枪支二支以上的；\n（三）非法制造、买卖、运输、邮寄、储存军用子弹十发以上、气枪铅弹五百发以上或者其他非军用子弹一百发以上的；\n（四）非法制造、买卖、运输、邮寄、储存手榴弹一枚以上的；\n（五）非法制造、买卖、运输、邮寄、储存爆炸装置的；\n（六）非法制造、买卖、运输、邮寄、储存炸药、发射药、黑火药一千克以上或者烟火药三千克以上、雷管三十枚以上或者导火索、导爆索三十米以上的；\n（七）具有生产爆炸物品资格的单位不按照规定的品种制造，或者具有销售、使用爆炸物品资格的单位超过限额买卖炸药、发射药、黑火药十千克以上或者烟火药三十千克以上、雷管三百枚以上或者导火索、导爆索三百米以上的；\n（八）多次非法制造、买卖、运输、邮寄、储存弹药、爆炸物的；\n（九）虽未达到上述最低数量标准，但具有造成严重后果等其他恶劣情节的。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2001_15"
          "最高人民法院关于审理非法制造、买卖、运输枪支、弹药、爆炸物等刑事案件具体应用法律若干问题的解释",
          "2009-11-16", 5, "1"⟩,
          "具有下列情形之一的，依照刑法第一百二十八条第一款的规定，以非法持有、私藏枪支、弹药罪定罪处罚：\n（一）非法持有、私藏军用枪支一支的；\n（二）非法持有、私藏以火药为动力发射枪弹的非军用枪支一支或者以压缩气体等为动力的其他非军用枪支二支以上的；\n（三）非法持有、私藏军用子弹二十发以上，气枪铅弹一千发以上或者其他非军用子弹二百发以上的；\n（四）非法持有、私藏手榴弹一枚以上的；\n（五）非法持有、私藏的弹药造成人员伤亡、财产损失的。"⟩,
        .relatedProvision, "持有私藏通道的机械数量标准。"⟩]
     methods := [.literal]
     conclusion := "纯数量机械适用下，不区分枪口比动能高低亦不考察玩具/娱乐摊点等主客观危害性，凡压缩气体枪支总数与气枪铅弹数达标即一律定罪并按数量倍数升档。"
     scopeNote := "此模型作为被《法释〔2018〕8号》纠偏的机械唯数量论对照基线。"
     externalFacts := ["涉案行为通道、压缩气体枪支总支数与气枪铅弹总发数。"] },
   fun c =>
     let totalGasGuns := c.highEnergyCompressedGasGuns + c.lowEnergyCompressedGasGuns
     match c.route with
     | .art125ManufactureTradeTransportStorage =>
       let (st, band?, _) := evaluateArt125WeaponsAndExplosives.expected
         { actOrBrokerageCommitted := c.conductCommitted
           compressedGasNonMilitaryGuns := totalGasGuns
           airGunLeadPellets := c.airGunLeadPellets }
       (st, band?)
     | .art128PossessionOrConcealment =>
       evaluateArt128PossessionConcealment.expected
         { possessionOrConcealmentCommitted := c.conductCommitted
           compressedGasNonMilitaryGuns := totalGasGuns
           airGunLeadPellets := c.airGunLeadPellets }⟩

/-- 对比规范二：《法释〔2018〕8号》第一项、第二项主客观相统一与反唯数量论实质校准模型：
高比动能压缩气体枪支独立达标的仍依法追究；但凡依赖枪口比动能较低的压缩气体枪支或气枪铅弹达到入罪或升档数量门槛时，
必须经司法机关综合评估社会危害性确证值得追究刑事责任（`comprehensiveHarmWarrantsCriminal`）及达到情节严重程度（`comprehensiveHarmReachesSerious`）。 -/
@[legal_model] def evaluateCompressedGasCalibrated2018 :
    LegalModel (CompressedGasCaseFacts → FactStatus × Option PublicSafetySentenceBand) :=
  ⟨{ source := ⟨⟨.pending "fashi_2018_8"
        "最高人民法院、最高人民检察院关于涉以压缩气体为动力的枪支、气枪铅弹刑事案件定罪量刑问题的批复",
        "2018-03-30", 1, "1"⟩,
        "一、对于非法制造、买卖、运输、邮寄、储存、持有、私藏、走私以压缩气体为动力且枪口比动能较低的枪支的行为，在决定是否追究刑事责任以及如何裁量刑罚时，不仅应当考虑涉案枪支的数量，而且应当充分考虑涉案枪支的外观、材质、发射物、购买场所和渠道、价格、用途、致伤力大小、是否易于通过改制提升致伤力，以及行为人的主观认知、动机目的、一贯表现、违法所得、是否规避调查等情节，综合评估社会危害性，坚持主客观相统一，确保罪责刑相适应。"⟩
     supporting := [
       ⟨⟨⟨.pending "fashi_2018_8"
          "最高人民法院、最高人民检察院关于涉以压缩气体为动力的枪支、气枪铅弹刑事案件定罪量刑问题的批复",
          "2018-03-30", 2, "1"⟩,
          "二、对于非法制造、买卖、运输、邮寄、储存、持有、私藏、走私气枪铅弹的行为，在决定是否追究刑事责任以及如何裁量刑罚时，应当综合考虑气枪铅弹的数量、用途以及行为人的动机目的、一贯表现、违法所得、是否规避调查等情节，综合评估社会危害性，确保罪责刑相适应。"⟩,
        .relatedProvision, "第二项明确气枪铅弹同样禁止唯数量机械入罪升档。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 125 "1"
          "非法制造、买卖、运输、邮寄、储存枪支、弹药、爆炸物的，处三年以上十年以下有期徒刑；情节严重的，处十年以上有期徒刑、无期徒刑或者死刑。",
        .relatedProvision, "第125条第1款重刑配置更须通过主客观相统一防止罪责刑失衡。"⟩,
       ⟨.inEdition ⟨"cn_08_001", "2024-03-01"⟩ 128 "1"
          "违反枪支管理规定，非法持有、私藏枪支、弹药的，处三年以下有期徒刑、拘役或者管制；情节严重的，处三年以上七年以下有期徒刑。",
        .relatedProvision, "第128条第1款持有私藏定罪量刑实质校准。"⟩]
     methods := [.purposive, .systematic]
     conclusion := "对于低比动能压缩气体枪支和气枪铅弹，数量达标仅是必要而非充分条件：综合评估否定刑事可罚性时不作为犯罪处理，综合评估未决时保持 `.undetermined`；仅在综合评估确证可罚时入罪，且升入“情节严重”亦须综合评估确证达到严重罪责程度（高比动能枪支自身已独立达标的除外）。"
     scopeNote := "高比动能压缩气体枪支（非枪口比动能较低枪支）且不依赖气枪铅弹折算时，维持《法释〔2001〕15号》标准。"
     externalFacts := ["涉案行为通道、高比动能与低比动能压缩气体枪支支数、气枪铅弹发数、司法综合社会危害性入罪评估及情节严重评估。"] },
   fun c =>
     let totalGas := c.highEnergyCompressedGasGuns + c.lowEnergyCompressedGasGuns
     let (highBasic, totalBasic, highSerious, totalSerious, basicBand, seriousBand) :
         Bool × Bool × Bool × Bool × PublicSafetySentenceBand × PublicSafetySentenceBand :=
       match c.route with
       | .art125ManufactureTradeTransportStorage =>
         let hPts := 500 * c.highEnergyCompressedGasGuns
         let tPts := 500 * totalGas + 2 * c.airGunLeadPellets
         (decide (1_000 ≤ hPts), decide (1_000 ≤ tPts),
          decide (5_000 ≤ hPts), decide (5_000 ≤ tPts),
          ⟨.threeToTenYearsFixedTerm, .noFine⟩,
          ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩)
       | .art128PossessionOrConcealment =>
         let hBasic := 500 * c.highEnergyCompressedGasGuns
         let tBasic := 500 * totalGas + c.airGunLeadPellets
         let hSer := 3000 * c.highEnergyCompressedGasGuns
         let tSer := 3000 * totalGas + 3 * c.airGunLeadPellets
         (decide (1_000 ≤ hBasic), decide (1_000 ≤ tBasic),
          decide (15_000 ≤ hSer), decide (15_000 ≤ tSer),
          ⟨.upToThreeYearsDetentionOrSurveillance, .noFine⟩,
          ⟨.threeToSevenYearsFixedTerm, .noFine⟩)
     if !totalBasic then
       (.negated, none)
     else
       match c.conductCommitted with
       | .negated => (.negated, none)
       | .undetermined => (.undetermined, none)
       | .established =>
         let convictionStatus : FactStatus :=
           if highBasic then .established
           else c.comprehensiveHarmWarrantsCriminal
         match convictionStatus with
         | .negated => (.negated, none)
         | .undetermined => (.undetermined, none)
         | .established =>
           if highSerious then
             (.established, some seriousBand)
           else if !totalSerious then
             (.established, some basicBand)
           else
             match c.comprehensiveHarmReachesSerious with
             | .established => (.established, some seriousBand)
             | .negated => (.established, some basicBand)
             | .undetermined => (.established, none)⟩

theorem art7GunPartsConversion_iff_and_30_part_boundaries (w s p : Nat) :
    convertGunPartsToWholeGuns.expected w s p = w + s + p / 30 ∧
    convertGunPartsToWholeGuns.expected 0 0 0 = 0 ∧
    convertGunPartsToWholeGuns.expected 0 0 29 = 0 ∧
    convertGunPartsToWholeGuns.expected 0 0 30 = 1 ∧
    convertGunPartsToWholeGuns.expected 0 0 31 = 1 ∧
    convertGunPartsToWholeGuns.expected 0 0 59 = 1 ∧
    convertGunPartsToWholeGuns.expected 0 0 60 = 2 ∧
    convertGunPartsToWholeGuns.expected 1 1 30 = 3 := by
  refine ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem art125WeightedAggregation_5xEscalation_and_grenade3_iff :
    -- 1. 六类枪弹单项入罪（1/1/2支、10/500/100发）与五倍升档（5/5/10支、50/2500/500发）的 ±1 精确边界
    art125GunAmmoWeightedPoints 1 0 0 0 0 0 = 1_000 ∧
    art125GunAmmoWeightedPoints 5 0 0 0 0 0 = 5_000 ∧
    art125GunAmmoWeightedPoints 0 1 0 0 0 0 = 1_000 ∧
    art125GunAmmoWeightedPoints 0 5 0 0 0 0 = 5_000 ∧
    art125GunAmmoWeightedPoints 0 0 1 0 0 0 = 500 ∧
    art125GunAmmoWeightedPoints 0 0 2 0 0 0 = 1_000 ∧
    art125GunAmmoWeightedPoints 0 0 9 0 0 0 = 4_500 ∧
    art125GunAmmoWeightedPoints 0 0 10 0 0 0 = 5_000 ∧
    art125GunAmmoWeightedPoints 0 0 0 9 0 0 = 900 ∧
    art125GunAmmoWeightedPoints 0 0 0 10 0 0 = 1_000 ∧
    art125GunAmmoWeightedPoints 0 0 0 49 0 0 = 4_900 ∧
    art125GunAmmoWeightedPoints 0 0 0 50 0 0 = 5_000 ∧
    art125GunAmmoWeightedPoints 0 0 0 0 499 0 = 998 ∧
    art125GunAmmoWeightedPoints 0 0 0 0 500 0 = 1_000 ∧
    art125GunAmmoWeightedPoints 0 0 0 0 2499 0 = 4_998 ∧
    art125GunAmmoWeightedPoints 0 0 0 0 2500 0 = 5_000 ∧
    art125GunAmmoWeightedPoints 0 0 0 0 0 99 = 990 ∧
    art125GunAmmoWeightedPoints 0 0 0 0 0 100 = 1_000 ∧
    art125GunAmmoWeightedPoints 0 0 0 0 0 499 = 4_990 ∧
    art125GunAmmoWeightedPoints 0 0 0 0 0 500 = 5_000 ∧
    -- 2. 跨品种混合累加见证：1支压缩气体非军用枪（500点）+ 250发气枪铅弹（500点）= 1_000 点精确达标
    evaluateArt125WeaponsAndExplosives.expected
      { actOrBrokerageCommitted := .established
        compressedGasNonMilitaryGuns := 1
        airGunLeadPellets := 249 } = (.negated, none, false) ∧
    evaluateArt125WeaponsAndExplosives.expected
      { actOrBrokerageCommitted := .established
        compressedGasNonMilitaryGuns := 1
        airGunLeadPellets := 250 } =
      (.established, some ⟨.threeToTenYearsFixedTerm, .noFine⟩, false) ∧
    -- 3. 爆炸物四项（炸药1000g/5000g、烟火药3000g/15000g、雷管30枚/150枚、导火索30m/150m）及手榴弹“1枚入罪、3枚（非5枚）情节严重”特则
    art125ExplosiveWeightedPoints 999 0 0 0 = 2_997 ∧
    art125ExplosiveWeightedPoints 1000 0 0 0 = 3_000 ∧
    art125ExplosiveWeightedPoints 5000 0 0 0 = 15_000 ∧
    art125ExplosiveWeightedPoints 0 2999 0 0 = 2_999 ∧
    art125ExplosiveWeightedPoints 0 3000 0 0 = 3_000 ∧
    art125ExplosiveWeightedPoints 0 15000 0 0 = 15_000 ∧
    art125ExplosiveWeightedPoints 0 0 29 0 = 2_900 ∧
    art125ExplosiveWeightedPoints 0 0 30 0 = 3_000 ∧
    art125ExplosiveWeightedPoints 0 0 150 0 = 15_000 ∧
    art125ExplosiveWeightedPoints 0 0 0 29 = 2_900 ∧
    art125ExplosiveWeightedPoints 0 0 0 30 = 3_000 ∧
    art125ExplosiveWeightedPoints 0 0 0 150 = 15_000 ∧
    evaluateArt125WeaponsAndExplosives.expected
      { actOrBrokerageCommitted := .established, handGrenades := 1 } =
      (.established, some ⟨.threeToTenYearsFixedTerm, .noFine⟩, false) ∧
    evaluateArt125WeaponsAndExplosives.expected
      { actOrBrokerageCommitted := .established, handGrenades := 2 } =
      (.established, some ⟨.threeToTenYearsFixedTerm, .noFine⟩, false) ∧
    evaluateArt125WeaponsAndExplosives.expected
      { actOrBrokerageCommitted := .established, handGrenades := 3 } =
      (.established, some ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩, false) ∧
    evaluateArt125WeaponsAndExplosives.expected
      { actOrBrokerageCommitted := .established
        explosiveDevices := 1
        explosiveDeviceSevereHazard := false } =
      (.established, some ⟨.threeToTenYearsFixedTerm, .noFine⟩, false) ∧
    evaluateArt125WeaponsAndExplosives.expected
      { actOrBrokerageCommitted := .established
        explosiveDevices := 1
        explosiveDeviceSevereHazard := true } =
      (.established, some ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩, false) := by
  repeat' (first | rfl | constructor)

theorem art125UnitDualPunishment_brokerAccomplice_and_art9ExplosiveLeniency_iff :
    -- 1. 第125条第3款单位双罚与《法释〔2001〕15号》第1条第2款介绍买卖共犯
    evaluateArt125WeaponsAndExplosives.expected
      { actOrBrokerageCommitted := .established
        isBrokerIntroducingSale := true
        isUnitOffender := true
        militaryGuns := 1 } =
      (.established, some ⟨.threeToTenYearsFixedTerm, .unitDualFine⟩, true) ∧
    evaluateArt125WeaponsAndExplosives.expected
      { actOrBrokerageCommitted := .established
        isUnitOffender := true
        militaryGuns := 5 } =
      (.established, some ⟨.tenYearsOrMoreLifeOrDeath, .unitDualFine⟩, false) ∧
    -- 2. 《法释〔2001〕15号》第9条第1至3款全称充要刻画与“三年内2次行政处罚 / 人员集中区域”排除边界
    (∀ f : Art9ExplosiveLeniencyFacts,
      (evaluateArt9NormalLivelihoodExplosives.expected f).1 ≠ .barredFromArt9Leniency ↔
        (f.forNormalProductionOrLivelihood = true ∧
         f.noSevereSocialHarm = true ∧
         f.genuineRepentance = true ∧
         f.inCrowdedPublicOrResidentialArea = false ∧
         f.priorAdminPenaltiesInThreeYears < 2)) ∧
    evaluateArt9NormalLivelihoodExplosives.expected
      ⟨true, true, true, false, false, 1, true⟩ = (.eligibleLenientAndNonSerious, true) ∧
    evaluateArt9NormalLivelihoodExplosives.expected
      ⟨true, true, true, true, false, 1, true⟩ = (.eligibleExemptionFromPenalty, true) ∧
    evaluateArt9NormalLivelihoodExplosives.expected
      ⟨true, true, true, true, false, 2, true⟩ = (.barredFromArt9Leniency, false) ∧
    evaluateArt9NormalLivelihoodExplosives.expected
      ⟨true, true, true, true, true, 0, true⟩ = (.barredFromArt9Leniency, false) := by
  refine ⟨rfl, rfl, ?_, rfl, rfl, rfl, rfl⟩
  intro f
  rcases f with ⟨normP, noH, rep, minP, crowd, adm, serQ⟩
  by_cases hAdm : 2 ≤ adm <;>
    cases normP <;> cases noH <;> cases rep <;> cases minP <;> cases crowd <;> cases serQ <;>
    simp [evaluateArt9NormalLivelihoodExplosives, hAdm] <;> omega

theorem art127TheftSnatching_vs_para2RobberyStateOrgan_and_singleMilitaryGun_progression :
    -- 1. 同一支“军用枪支（1支）”在三大罪名间的严格三阶法定刑跃升：
    --    第128条第1款非法持有/私藏（0..36个月） -> 第125条第1款非法制造/买卖/运输/储存（36..120个月） -> 第127条第1款盗窃/抢夺（120个月以上/无期/死刑）！
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, militaryGuns := 1 } =
      (.established, some ⟨.upToThreeYearsDetentionOrSurveillance, .noFine⟩) ∧
    evaluateArt125WeaponsAndExplosives.expected
      { actOrBrokerageCommitted := .established, militaryGuns := 1 } =
      (.established, some ⟨.threeToTenYearsFixedTerm, .noFine⟩, false) ∧
    evaluateArt127TheftSnatchingRobbery.expected
      { modality := .ordinaryTheftOrSnatching
        actCommitted := .established
        militaryGuns := 1 } =
      (.established, some ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩) ∧
    -- 2. 一般盗窃抢夺手榴弹 1 枚亦直接属第127条第1款“情节严重”（120个月以上/无期/死刑），而非军用火药枪 1 支为 36..120 个月、5 支升入 120 个月以上
    evaluateArt127TheftSnatchingRobbery.expected
      { modality := .ordinaryTheftOrSnatching
        actCommitted := .established
        handGrenades := 1 } =
      (.established, some ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩) ∧
    evaluateArt127TheftSnatchingRobbery.expected
      { modality := .ordinaryTheftOrSnatching
        actCommitted := .established
        gunpowderNonMilitaryGuns := 1 } =
      (.established, some ⟨.threeToTenYearsFixedTerm, .noFine⟩) ∧
    evaluateArt127TheftSnatchingRobbery.expected
      { modality := .ordinaryTheftOrSnatching
        actCommitted := .established
        gunpowderNonMilitaryGuns := 5 } =
      (.established, some ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩) ∧
    -- 3. 第127条第2款抢劫或盗窃抢夺国家机关、军警人员、民兵枪弹爆炸物：哪怕仅 1 支非军用压缩气体枪或 1 发子弹，亦直接处 120 个月以上/无期/死刑
    evaluateArt127TheftSnatchingRobbery.expected
      { modality := .robberyOfWeapons
        actCommitted := .established
        compressedGasNonMilitaryGuns := 1 } =
      (.established, some ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩) ∧
    evaluateArt127TheftSnatchingRobbery.expected
      { modality := .theftOrSnatchingFromStateMilitaryPoliceMilitia
        actCommitted := .established
        militaryBullets := 1 } =
      (.established, some ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩) := by
  decide

theorem art128PossessionVsStorage_art8Distinction_and_2xAmmo_2To5Gun_ladder_iff :
    -- 1. 《法释〔2001〕15号》第8条“非法储存” vs “非法持有” vs “私藏”精确分流
    classifyCustodyOrPossession.expected ⟨true, false, false, false, false⟩ =
      some .art125IllegalStorage ∧
    classifyCustodyOrPossession.expected ⟨false, true, false, false, true⟩ =
      some .art125IllegalStorage ∧
    classifyCustodyOrPossession.expected ⟨false, false, true, true, false⟩ =
      some .art128SecretConcealment ∧
    classifyCustodyOrPossession.expected ⟨false, false, false, false, true⟩ =
      some .art128IllegalPossession ∧
    classifyCustodyOrPossession.expected ⟨false, false, false, false, false⟩ = none ∧
    -- 2. 第128条第1款 ×《法释〔2001〕15号》第5条全部七项标的入罪（1/1/2支、20/1000/200发、1枚）与升档（2/2/5支、100/5000/1000发、3枚）±1 精确边界
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, militaryGuns := 1 } =
      (.established, some ⟨.upToThreeYearsDetentionOrSurveillance, .noFine⟩) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, militaryGuns := 2 } =
      (.established, some ⟨.threeToSevenYearsFixedTerm, .noFine⟩) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, gunpowderNonMilitaryGuns := 1 } =
      (.established, some ⟨.upToThreeYearsDetentionOrSurveillance, .noFine⟩) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, gunpowderNonMilitaryGuns := 2 } =
      (.established, some ⟨.threeToSevenYearsFixedTerm, .noFine⟩) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, compressedGasNonMilitaryGuns := 1 } =
      (.negated, none) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, compressedGasNonMilitaryGuns := 2 } =
      (.established, some ⟨.upToThreeYearsDetentionOrSurveillance, .noFine⟩) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, compressedGasNonMilitaryGuns := 4 } =
      (.established, some ⟨.upToThreeYearsDetentionOrSurveillance, .noFine⟩) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, compressedGasNonMilitaryGuns := 5 } =
      (.established, some ⟨.threeToSevenYearsFixedTerm, .noFine⟩) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, militaryBullets := 19 } =
      (.negated, none) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, militaryBullets := 20 } =
      (.established, some ⟨.upToThreeYearsDetentionOrSurveillance, .noFine⟩) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, militaryBullets := 99 } =
      (.established, some ⟨.upToThreeYearsDetentionOrSurveillance, .noFine⟩) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, militaryBullets := 100 } =
      (.established, some ⟨.threeToSevenYearsFixedTerm, .noFine⟩) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, airGunLeadPellets := 999 } =
      (.negated, none) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, airGunLeadPellets := 1000 } =
      (.established, some ⟨.upToThreeYearsDetentionOrSurveillance, .noFine⟩) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, airGunLeadPellets := 4999 } =
      (.established, some ⟨.upToThreeYearsDetentionOrSurveillance, .noFine⟩) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, airGunLeadPellets := 5000 } =
      (.established, some ⟨.threeToSevenYearsFixedTerm, .noFine⟩) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, otherNonMilitaryBullets := 199 } =
      (.negated, none) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, otherNonMilitaryBullets := 200 } =
      (.established, some ⟨.upToThreeYearsDetentionOrSurveillance, .noFine⟩) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, otherNonMilitaryBullets := 999 } =
      (.established, some ⟨.upToThreeYearsDetentionOrSurveillance, .noFine⟩) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, otherNonMilitaryBullets := 1000 } =
      (.established, some ⟨.threeToSevenYearsFixedTerm, .noFine⟩) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, handGrenades := 1 } =
      (.established, some ⟨.upToThreeYearsDetentionOrSurveillance, .noFine⟩) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, handGrenades := 2 } =
      (.established, some ⟨.upToThreeYearsDetentionOrSurveillance, .noFine⟩) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, handGrenades := 3 } =
      (.established, some ⟨.threeToSevenYearsFixedTerm, .noFine⟩) := by
  repeat' (first | rfl | constructor)

theorem art125_vs_art128_threshold_and_custodial_asymmetry :
    -- 1. 子弹入罪不对称（10..19发军用子弹、500..999发气枪铅弹、100..199发其他非军用子弹）：第125条已处 36..120 个月，而第128条持有私藏尚未入罪！
    evaluateArt125WeaponsAndExplosives.expected
      { actOrBrokerageCommitted := .established, militaryBullets := 10 } =
      (.established, some ⟨.threeToTenYearsFixedTerm, .noFine⟩, false) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, militaryBullets := 19 } =
      (.negated, none) ∧
    -- 2. 枪支升档不对称（2..4支军用/火药非军用枪，或 5..9支压缩气体非军用枪）：第128条已升入其封顶重档“情节严重”（36..84个月），而第125条尚处基础档（36..120个月），但第125条基础档上限（120个月）仍严格高于第128条封顶重档上限（84个月）！
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established, compressedGasNonMilitaryGuns := 5 } =
      (.established, some ⟨.threeToSevenYearsFixedTerm, .noFine⟩) ∧
    evaluateArt125WeaponsAndExplosives.expected
      { actOrBrokerageCommitted := .established, compressedGasNonMilitaryGuns := 5 } =
      (.established, some ⟨.threeToTenYearsFixedTerm, .noFine⟩, false) ∧
    sentenceBandStrictlyHeavier
      ⟨.threeToTenYearsFixedTerm, .noFine⟩
      ⟨.threeToSevenYearsFixedTerm, .noFine⟩ = true := by
  decide

theorem fashi2018_8_lowEnergyCompressedGas_and_leadPellet_calibrated_iff :
    -- 1. 高比动能压缩气体枪支自身达标且不涉及气枪铅弹时，《法释〔2018〕8号》校准结果与《法释〔2001〕15号》完全一致
    (∀ (r : CompressedGasOffenceRoute) (hGuns : Nat) (w s : FactStatus),
      (r = .art125ManufactureTradeTransportStorage ∧ (hGuns = 2 ∨ hGuns = 10)) ∨
      (r = .art128PossessionOrConcealment ∧ (hGuns = 2 ∨ hGuns = 5)) →
      evaluateCompressedGasCalibrated2018.expected
        { route := r
          conductCommitted := .established
          highEnergyCompressedGasGuns := hGuns
          lowEnergyCompressedGasGuns := 0
          airGunLeadPellets := 0
          comprehensiveHarmWarrantsCriminal := w
          comprehensiveHarmReachesSerious := s } =
      evaluateCompressedGasMechanicalCount.expected
        { route := r
          conductCommitted := .established
          highEnergyCompressedGasGuns := hGuns
          lowEnergyCompressedGasGuns := 0
          airGunLeadPellets := 0
          comprehensiveHarmWarrantsCriminal := w
          comprehensiveHarmReachesSerious := s }) ∧
    -- 2. 低比动能压缩气体枪支（如娱乐气球摊 2 支或 10 支）或气枪铅弹（500 发或 2500 发）：
    --    机械唯数量论径直判处 3..10 年乃至 10 年以上重刑，而《法释〔2018〕8号》在综合评估否定可罚性时明确出罪（`.negated`），在可罚但否定情节严重时阻断机械升入十年以上重刑！
    evaluateCompressedGasMechanicalCount.expected
      { route := .art125ManufactureTradeTransportStorage
        conductCommitted := .established
        lowEnergyCompressedGasGuns := 10
        comprehensiveHarmWarrantsCriminal := .negated
        comprehensiveHarmReachesSerious := .negated } =
      (.established, some ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩) ∧
    evaluateCompressedGasCalibrated2018.expected
      { route := .art125ManufactureTradeTransportStorage
        conductCommitted := .established
        lowEnergyCompressedGasGuns := 10
        comprehensiveHarmWarrantsCriminal := .negated
        comprehensiveHarmReachesSerious := .negated } = (.negated, none) ∧
    evaluateCompressedGasCalibrated2018.expected
      { route := .art125ManufactureTradeTransportStorage
        conductCommitted := .established
        lowEnergyCompressedGasGuns := 10
        comprehensiveHarmWarrantsCriminal := .established
        comprehensiveHarmReachesSerious := .negated } =
      (.established, some ⟨.threeToTenYearsFixedTerm, .noFine⟩) ∧
    evaluateCompressedGasCalibrated2018.expected
      { route := .art125ManufactureTradeTransportStorage
        conductCommitted := .established
        airGunLeadPellets := 2500
        comprehensiveHarmWarrantsCriminal := .established
        comprehensiveHarmReachesSerious := .established } =
      (.established, some ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩) := by
  refine ⟨?_, by decide, by decide, by decide, by decide⟩
  intro r hGuns w s hCond
  rcases hCond with ⟨rfl, rfl | rfl⟩ | ⟨rfl, rfl | rfl⟩ <;>
    cases w <;> cases s <;> decide

theorem fashi2018_8_vs_mechanicalCount_disagree_and_undetermined_preservation :
    -- 1. 综合社会危害性评估尚待核实（`.undetermined`）时，第125条与第128条通道均忠实保留 `.undetermined`，绝不静默作为有罪或无罪处理
    evaluateCompressedGasCalibrated2018.expected
      { route := .art125ManufactureTradeTransportStorage
        conductCommitted := .established
        lowEnergyCompressedGasGuns := 2
        comprehensiveHarmWarrantsCriminal := .undetermined
        comprehensiveHarmReachesSerious := .undetermined } = (.undetermined, none) ∧
    evaluateCompressedGasCalibrated2018.expected
      { route := .art128PossessionOrConcealment
        conductCommitted := .established
        airGunLeadPellets := 1000
        comprehensiveHarmWarrantsCriminal := .undetermined
        comprehensiveHarmReachesSerious := .undetermined } = (.undetermined, none) ∧
    evaluateCompressedGasCalibrated2018.expected
      { route := .art128PossessionOrConcealment
        conductCommitted := .established
        lowEnergyCompressedGasGuns := 5
        comprehensiveHarmWarrantsCriminal := .established
        comprehensiveHarmReachesSerious := .undetermined } = (.established, none) ∧
    -- 2. 在行为事实与综合评估均已查清的确定案件域上，《法释〔2001〕15号》机械唯数量论与《法释〔2018〕8号》主客观实质校准构成严格真值分歧（`Interpretation.DisagreeOn`）
    Interpretation.DisagreeOn
      (fun c : CompressedGasCaseFacts =>
        c.conductCommitted = .established ∧
        c.comprehensiveHarmWarrantsCriminal ≠ .undetermined ∧
        c.comprehensiveHarmReachesSerious ≠ .undetermined)
      (fun c => (evaluateCompressedGasMechanicalCount.expected c).1 = .established)
      (fun c => (evaluateCompressedGasCalibrated2018.expected c).1 = .established) := by
  refine ⟨by decide, by decide, by decide, ?_⟩
  let witness : CompressedGasCaseFacts :=
    { route := .art128PossessionOrConcealment
      conductCommitted := .established
      highEnergyCompressedGasGuns := 0
      lowEnergyCompressedGasGuns := 2
      airGunLeadPellets := 0
      comprehensiveHarmWarrantsCriminal := .negated
      comprehensiveHarmReachesSerious := .negated }
  refine ⟨witness, ?_, .inl ⟨?_, ?_⟩⟩
  · simp [witness]
  · decide
  · decide

/-! ## 六、编译期辅助边界与全部36个法律模型条号、增设号及款项定位回归核验 -/

example :
    [custodialCeilingOrder (some 12), custodialCeilingOrder (some 180), custodialCeilingOrder none,
     fineModeWeight .noFine, fineModeWeight .concurrentOrStandaloneFine, fineModeWeight .unitDualFine] =
    [12, 180, 1000, 0, 1, 1] := rfl

example :
    -- 补全尚未单独触发的分支见证，确保每一守卫、析取项与三值分支均被证明树精确锚定
    evaluateArt125WeaponsAndExplosives.expected
      { actOrBrokerageCommitted := .established, repeatedAmmoOrExplosives := true } =
      (.established, some ⟨.threeToTenYearsFixedTerm, .noFine⟩, false) ∧
    evaluateArt125WeaponsAndExplosives.expected
      { actOrBrokerageCommitted := .established, otherSevereConsequences := true } =
      (.established, some ⟨.threeToTenYearsFixedTerm, .noFine⟩, false) ∧
    evaluateArt125WeaponsAndExplosives.expected
      { actOrBrokerageCommitted := .established
        militaryGuns := 1
        otherSevereConsequences := true } =
      (.established, some ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩, false) ∧
    evaluateArt125WeaponsAndExplosives.expected
      { actOrBrokerageCommitted := .negated, militaryGuns := 1 } = (.negated, none, false) ∧
    evaluateArt125WeaponsAndExplosives.expected
      { actOrBrokerageCommitted := .undetermined, militaryGuns := 1 } = (.undetermined, none, false) ∧
    evaluateArt125WeaponsAndExplosives.expected
      { actOrBrokerageCommitted := .undetermined, militaryGuns := 0 } = (.negated, none, false) ∧
    evaluateArt127TheftSnatchingRobbery.expected
      { modality := .ordinaryTheftOrSnatching
        actCommitted := .established
        explosiveDevices := 1
        explosiveDeviceSevereHazard := false } =
      (.established, some ⟨.threeToTenYearsFixedTerm, .noFine⟩) ∧
    evaluateArt127TheftSnatchingRobbery.expected
      { modality := .ordinaryTheftOrSnatching
        actCommitted := .established
        explosiveDevices := 1
        explosiveDeviceSevereHazard := true } =
      (.established, some ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩) ∧
    evaluateArt127TheftSnatchingRobbery.expected
      { modality := .ordinaryTheftOrSnatching
        actCommitted := .established
        highExplosivesGrams := 1000 } =
      (.established, some ⟨.threeToTenYearsFixedTerm, .noFine⟩) ∧
    evaluateArt127TheftSnatchingRobbery.expected
      { modality := .ordinaryTheftOrSnatching
        actCommitted := .established
        highExplosivesGrams := 5000 } =
      (.established, some ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩) ∧
    evaluateArt127TheftSnatchingRobbery.expected
      { modality := .ordinaryTheftOrSnatching
        actCommitted := .established
        otherSevereConsequences := true } =
      (.established, some ⟨.threeToTenYearsFixedTerm, .noFine⟩) ∧
    evaluateArt127TheftSnatchingRobbery.expected
      { modality := .ordinaryTheftOrSnatching
        actCommitted := .established
        highExplosivesGrams := 1000
        otherSevereConsequences := true } =
      (.established, some ⟨.tenYearsOrMoreLifeOrDeath, .noFine⟩) ∧
    evaluateArt127TheftSnatchingRobbery.expected
      { modality := .robberyOfWeapons, actCommitted := .established } = (.negated, none) ∧
    evaluateArt127TheftSnatchingRobbery.expected
      { modality := .theftOrSnatchingFromStateMilitaryPoliceMilitia, actCommitted := .established } =
      (.negated, none) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established
        ammoCausedCasualtyOrPropertyLoss := true } =
      (.established, some ⟨.upToThreeYearsDetentionOrSurveillance, .noFine⟩) ∧
    evaluateArt128PossessionConcealment.expected
      { possessionOrConcealmentCommitted := .established
        militaryGuns := 1
        otherSevereConsequences := true } =
      (.established, some ⟨.threeToSevenYearsFixedTerm, .noFine⟩) := by
  repeat' (first | rfl | constructor)

example :
    let positions := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (r.source :: r.supporting.map (·.source)).map fun t =>
        (t.provision.article, t.provision.paragraph)
    [publicSafetyCustodialTiers.reading,
     publicSafetyFineModes.reading,
     publicSafetyMonthBounds.reading,
     publicSafetyMonthsWithinTier.reading,
     publicSafetyAllowsLifeOrDeath.reading,
     dangerousMethodModalities.reading,
     publicSafetyMentalStates.reading,
     dangerousMethodTierOutcomes.reading,
     evaluateArt114And115.reading,
     trafficResponsibilityLevels.reading,
     trafficArt2Para2Aggravators.reading,
     trafficInstigatorRoles.reading,
     art234BodilyHarmGrades.reading,
     trafficDispositionCharges.reading,
     trafficLocalLossThresholdsValid.reading,
     evaluateArt232Homicide.reading,
     evaluateArt234IntentionalInjury.reading,
     evaluateArt133TrafficAccident.reading,
     evaluateTrafficInstigatorLiability.reading,
     obstructingSafeDrivingModes.reading,
     art133_2CompetitionWinners.reading,
     evaluateArt133_2ObstructingSafeDriving.reading,
     firearmPropulsionCategories.reading,
     ammunitionCategories.reading,
     custodyOrPossessionNatures.reading,
     art127AcquisitionModalities.reading,
     art9ExplosiveLeniencyOutcomes.reading,
     compressedGasOffenceRoutes.reading,
     convertGunPartsToWholeGuns.reading,
     classifyCustodyOrPossession.reading,
     evaluateArt125WeaponsAndExplosives.reading,
     evaluateArt9NormalLivelihoodExplosives.reading,
     evaluateArt127TheftSnatchingRobbery.reading,
     evaluateArt128PossessionConcealment.reading,
     evaluateCompressedGasMechanicalCount.reading,
     evaluateCompressedGasCalibrated2018.reading].map positions =
    [[(133, "1"), (.inserted 133 2, "1"), (128, "1"), (114, "1"), (115, "1")],
     [(.inserted 133 2, "1"), (114, "1"), (125, "3")],
     [(99, "1"), (.inserted 133 2, "1"), (128, "1"), (133, "1"), (114, "1"), (115, "1")],
     [(99, "1"), (133, "1")],
     [(115, "1"), (133, "1")],
     [(114, "1"), (115, "1")],
     [(115, "2"), (114, "1")],
     [(115, "1"), (114, "1"), (115, "2")],
     [(114, "1"), (115, "1"), (115, "2")],
     [(2, "1"), (1, "1")],
     [(2, "2")],
     [(5, "2"), (7, "1")],
     [(234, "2"), (234, "1")],
     [(133, "1"), (232, "1"), (234, "2")],
     [(9, "1"), (99, "1")],
     [(232, "1")],
     [(234, "2"), (234, "1")],
     [(133, "1"), (2, "1"), (2, "2"), (3, "1"), (4, "1"), (5, "1"), (6, "1"), (8, "1"), (232, "1"), (234, "2")],
     [(5, "2"), (7, "1"), (133, "1")],
     [(.inserted 133 2, "1"), (.inserted 133 2, "2")],
     [(.inserted 133 2, "3"), (.inserted 133 2, "1")],
     [(.inserted 133 2, "1"), (.inserted 133 2, "2"), (.inserted 133 2, "3")],
     [(1, "1")],
     [(5, "1")],
     [(8, "1"), (8, "2"), (8, "3")],
     [(127, "2"), (127, "1")],
     [(9, "1"), (9, "2"), (9, "3")],
     [(1, "1"), (2, "1")],
     [(7, "1")],
     [(8, "1"), (8, "2"), (8, "3")],
     [(125, "1"), (125, "3"), (1, "1"), (1, "2"), (2, "1")],
     [(9, "1"), (9, "2"), (9, "3")],
     [(127, "1"), (127, "2"), (4, "1"), (4, "2")],
     [(128, "1"), (5, "1"), (5, "2")],
     [(1, "1"), (5, "1")],
     [(1, "1"), (2, "1"), (125, "1"), (128, "1")]] := rfl

/-- 《法释〔2018〕8号》娱乐气枪摊点典型判例校准验证：
暴露纯按《法释〔2001〕15号》6支压缩气体枪支机械判处3–10年有期徒刑的重罪假阳性，并验证三值社会危害性司法裁量护栏。 -/
private theorem typicalCase_fashi2018_8_carnivalAirGunStall_calibration :
    let stallNegated : CompressedGasCaseFacts :=
      { route := .art125ManufactureTradeTransportStorage,
        conductCommitted := .established,
        highEnergyCompressedGasGuns := 0,
        lowEnergyCompressedGasGuns := 6,
        airGunLeadPellets := 0,
        comprehensiveHarmWarrantsCriminal := .negated,
        comprehensiveHarmReachesSerious := .negated }
    evaluateCompressedGasMechanicalCount.expected stallNegated =
      (.established, some ⟨.threeToTenYearsFixedTerm, .noFine⟩) ∧
    evaluateCompressedGasCalibrated2018.expected stallNegated = (.negated, none) ∧
    evaluateCompressedGasCalibrated2018.expected
      { stallNegated with comprehensiveHarmWarrantsCriminal := .undetermined } =
      (.undetermined, none) ∧
    evaluateCompressedGasCalibrated2018.expected
      { stallNegated with comprehensiveHarmWarrantsCriminal := .established } =
      (.established, some ⟨.threeToTenYearsFixedTerm, .noFine⟩) := by
  decide

end CnLaw.Semantics.Criminal.GeneralProvisions.TrafficAndWeaponsPublicSafety
