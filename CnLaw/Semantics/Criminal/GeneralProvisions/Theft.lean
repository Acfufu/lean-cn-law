import CnLaw.Kernel.LegalModel.Attributes

/-!
# 《中华人民共和国刑法》盗窃罪（第264条、第265条）与司法解释定罪量刑模型

主法源：《中华人民共和国刑法》（2023-12-29 刑法修正案（十二）修正，2024-03-01 施行，`cn_08_001`）
第264条、第265条。
配套司法解释：
1. 《最高人民法院、最高人民检察院关于办理盗窃刑事案件适用法律若干问题的解释》
   （`法释〔2013〕8号`，2013-04-04 施行，待登记标识 `fashi_2013_8`）第1至3条、第6至9条、第12至14条；
2. 《最高人民检察院关于单位有关人员组织实施盗窃行为如何适用法律问题的批复》
   （`高检发释字〔2002〕5号`，2002-08-09 印发，待登记标识 `gaojianfashizi_2002_5`）。

阅读导航与共用计算口径：
1. **金额与比例**：全部金额统一以整数“分”（`Nat`，`1 元 = 100 分`）精确计量；《法释〔2013〕8号》第2条与第6条“百分之五十”折算统一采用整数交叉相乘（`largerFloorFen ≤ 2 * stolenFen`、`hugeFloorFen ≤ 2 * stolenFen`、`especiallyHugeFloorFen ≤ 2 * stolenFen`），绝不引入浮点数或向下截断除法。
2. **第264条五条入罪路径与四类特殊盗窃行为要件**：联读第264条与《法释〔2013〕8号》第1、3条，核验地方三档数额幅度合法性（1000至3000元、3万至10万元、30万至50万元及两高批准要件）、六级全额/半额阈值在任意合法地方标准下的严格无重叠分离，以及多次盗窃（2年内3次以上）、入户盗窃（非法进入供家庭生活且与外界相对隔离住所）、携带凶器盗窃（国家禁止携带器械免证犯罪目的 vs 其他危险器械须证违法犯罪目的）、扒窃（公共场所或公共交通工具 + 随身携带财物）的充要条件。
3. **第2条半额入罪与第6条半额升档的不对称结构**：证明第2条第1、2项（盗窃刑罚前科、1年内盗窃行政处罚）仅激活“数额较大”50%入罪，不激活第6条“其他严重情节/其他特别严重情节”50%升档；而入户盗窃、携带凶器盗窃及第2条第3至8项同时激活50%升档（多次盗窃、扒窃本身不单独激活第6条半额升档）。
4. **出罪、从宽与未遂追诉门禁（第7、8、9、12条）**：核验基本档认罪悔罪退赃退赔不起诉/免罚门禁、偷拿家庭成员或近亲属财物获谅解出罪及非亲属共犯区分、国有馆藏文物三级映射、盗窃未遂严限“数额巨大财物/珍贵文物/其他情节严重”追诉门禁（普通较大数额目标未遂出罪）以及既未遂并存同档从既遂、异档择重规则。
5. **第14条罚金刑刚性区间与500元以下特殊盗窃文义空集分析**：证明在任意合法地方标准下，一切数额型（含50%半额）盗窃均满足 `50_000 ≤ stolenFen`（500元以上），文义区间 `[100_000, 2 * stolenFen]` 恒非空；而在已查明正数数额但低于500元（`0 < stolenFen < 50_000`）的扒窃、入户等特殊盗窃中，文义联立无解，须经 `max 100_000 (2 * stolenFen)` 保底协调为1000元唯一法定最低罚金；无盗窃数额或无法计算时适用1000元至10万元区间。
6. **第265条盗接通信线路、复制电信码号转致与单位组织盗窃自然人归责**：核验第265条“以牟利为目的”刚性前置要件，以及《高检发释字〔2002〕5号》与《法释〔2013〕8号》第13条下单位本身不构成盗窃罪、直接责任人员（组织者、指使者、直接实施者）按第264条自然人犯罪追责的归责边界。
-/

namespace CnLaw.Semantics.Criminal.GeneralProvisions.Theft
open CnLaw CnLaw.Organization

@[legal_auxiliary "三值合取的确证等价，供累积构成要件化简"]
private theorem both (a b : FactStatus) :
    a.and b = .established ↔ a = .established ∧ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值析取的确证等价，供择一入罪或加重情节化简"]
private theorem either (a b : FactStatus) :
    a.or b = .established ↔ a = .established ∨ b = .established := by
  cases a <;> cases b <;> decide

@[legal_auxiliary "三值否定的确证等价，供除外与出罪条件化简"]
private theorem negative (a : FactStatus) :
    a.not = .established ↔ a = .negated := by
  cases a <;> decide

/-! ## 一、第264条五类法定入罪路径、三档量刑阶梯与《法释〔2013〕8号》第1、3条基础界定 -/

/-- 《刑法》第264条并列规定的五类法定入罪路径。 -/
@[legal_model, legal_non_action] inductive TheftConvictionRoute where
  | largerAmount
  | repeatedTheft
  | burglary
  | armedTheft
  | pickpocketing
  deriving DecidableEq, Repr

@[legal_model] def theftConvictionRoutes : LegalModel (List TheftConvictionRoute) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 264, "1"⟩,
        "盗窃公私财物，数额较大的，或者多次盗窃、入户盗窃、携带凶器盗窃、扒窃的，处三年以下有期徒刑、拘役或者管制，并处或者单处罚金；数额巨大或者有其他严重情节的，处三年以上十年以下有期徒刑，并处罚金；数额特别巨大或者有其他特别严重情节的，处十年以上有期徒刑或者无期徒刑，并处罚金或者没收财产。"⟩
     methods := [.literal]
     conclusion := "第264条确立数额较大与四类不以数额较大为前提的行为类型共五条入罪路径。"
     scopeNote := "各特殊行为类型的具体认定要件结合《法释〔2013〕8号》第3条核定。" },
   [.largerAmount, .repeatedTheft, .burglary, .armedTheft, .pickpocketing]⟩

@[legal_model] def theftConvictionRouteTerms :
    LegalModel.EnumerationMapping theftConvictionRoutes where
  entries := [
    ("数额较大的", [.largerAmount]),
    ("多次盗窃", [.repeatedTheft]),
    ("入户盗窃", [.burglary]),
    ("携带凶器盗窃", [.armedTheft]),
    ("扒窃", [.pickpocketing])]

/-- 《刑法》第264条盗窃罪三档法定刑幅度。 -/
@[legal_model, legal_non_action] inductive TheftSentencingTier where
  | basic
  | hugeOrSerious
  | especiallyHugeOrSerious
  deriving DecidableEq, Repr

@[legal_model] def theftSentencingTiers : LegalModel (List TheftSentencingTier) :=
  ⟨{ source := theftConvictionRoutes.reading.source
     methods := [.literal]
     conclusion := "盗窃罪按数额与情节划分为基本档、数额巨大或有其他严重情节档、数额特别巨大或有其他特别严重情节档。"
     scopeNote := "财产刑适用范围及罚金上下限结合《法释〔2013〕8号》第14条核定。" },
   [.basic, .hugeOrSerious, .especiallyHugeOrSerious]⟩

@[legal_model] def theftSentencingTierTerms :
    LegalModel.EnumerationMapping theftSentencingTiers where
  entries := [
    ("三年以下有期徒刑", [.basic]),
    ("三年以上十年以下有期徒刑", [.hugeOrSerious]),
    ("十年以上有期徒刑或者无期徒刑", [.especiallyHugeOrSerious])]

/-- 第264条三档自由刑月数边界 `(下限月数, 有期徒刑上限月数)`；`none` 表示最高可判处无期徒刑。 -/
@[legal_model] def theftTierCustodialBounds :
    LegalModel (TheftSentencingTier → Nat × Option Nat) :=
  ⟨{ source := theftConvictionRoutes.reading.source
     methods := [.literal]
     conclusion := "基本档有期徒刑上限为36个月（含拘役、管制，下限记0）；第二档为36至120个月；第三档为120个月以上有期徒刑或无期徒刑。"
     scopeNote := "有期徒刑单罪上限及总和刑期规则另由刑法总则第45、69条规制。" },
   fun tier =>
     match tier with
     | .basic => (0, some 36)
     | .hugeOrSerious => (36, some 120)
     | .especiallyHugeOrSerious => (120, none)⟩

/-- 省级高院、检察院依《法释〔2013〕8号》第1条第1、2款确定的地方执行数额标准（单位：分）。 -/
@[legal_model] structure RegionalTheftThresholds where
  largerFloorFen : Nat
  hugeFloorFen : Nat
  especiallyHugeFloorFen : Nat
  approvedBySpcAndSpp : FactStatus

/-- 《法释〔2013〕8号》第1条第1、2款：地方具体数额标准须同时落入全国法定幅度（1000至3000元、3万至10万元、30万至50万元）并报最高法、最高检批准。 -/
@[legal_model] def validateRegionalThresholds :
    LegalModel (RegionalTheftThresholds → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_8" "最高人民法院、最高人民检察院关于办理盗窃刑事案件适用法律若干问题的解释",
        "2013-04-04", 1, "1"⟩,
        "盗窃公私财物价值一千元至三千元以上、三万元至十万元以上、三十万元至五十万元以上的，应当分别认定为刑法第二百六十四条规定的“数额较大”、“数额巨大”、“数额特别巨大”。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨⟨⟨.pending "fashi_2013_8" "最高人民法院、最高人民检察院关于办理盗窃刑事案件适用法律若干问题的解释",
          "2013-04-04", 1, "2"⟩,
        "各省、自治区、直辖市高级人民法院、人民检察院可以根据本地区经济发展状况，并考虑社会治安状况，在前款规定的数额幅度内，确定本地区执行的具体数额标准，报最高人民法院、最高人民检察院批准。"⟩,
        .authoritativeInterpretation, "省级执行标准须在第一款法定幅度内确定并报两高批准。"⟩]
     conclusion := "数额较大标准限100,000至300,000分，数额巨大标准限3,000,000至10,000,000分，数额特别巨大标准限30,000,000至50,000,000分，且须经两高批准。"
     scopeNote := "跨地区公共交通工具盗窃地点无法查证时，依第1条第3款按受理案件所在地省级标准输入。"
     assumptions := ["全部金额换算为整数分（1元 = 100分）。"]
     externalFacts := ["案发地或受理地省级两院确定的数额标准及两高批准状态。"] },
   fun r =>
     let bandsOk := FactStatus.ofBool (decide (
       100_000 ≤ r.largerFloorFen ∧ r.largerFloorFen ≤ 300_000 ∧
       3_000_000 ≤ r.hugeFloorFen ∧ r.hugeFloorFen ≤ 10_000_000 ∧
       30_000_000 ≤ r.especiallyHugeFloorFen ∧ r.especiallyHugeFloorFen ≤ 50_000_000))
     r.approvedBySpcAndSpp.and bandsOk⟩

/-- 《法释〔2013〕8号》第3条第1款：“二年内盗窃三次以上的，应当认定为‘多次盗窃’。” -/
@[legal_model] def evaluateRepeatedTheft :
    LegalModel (FactStatus → Nat → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_8" "最高人民法院、最高人民检察院关于办理盗窃刑事案件适用法律若干问题的解释",
        "2013-04-04", 3, "1"⟩,
        "二年内盗窃三次以上的，应当认定为“多次盗窃”。"⟩
     methods := [.literal]
     supporting := [
       ⟨theftConvictionRoutes.reading.source, .relatedProvision, "对应《刑法》第264条“多次盗窃”入罪路径。"⟩]
     conclusion := "各次盗窃发生在二年期间内且盗窃次数满3次即构成多次盗窃；不满3次不构成。"
     scopeNote := "“二年内”历法跨度由外部按自然年期间核定后输入，不按固定730日折算。"
     externalFacts := ["各次盗窃行为是否处于同一二年自然期间内及核实盗窃次数。"] },
   fun withinTwoYears theftCount =>
     withinTwoYears.and (FactStatus.ofBool (decide (3 ≤ theftCount)))⟩

/-- 《法释〔2013〕8号》第3条第2款“入户盗窃”的四项累积事实要件。 -/
@[legal_model] structure BurglaryFacts where
  illegalEntry : FactStatus
  familyLivingResidence : FactStatus
  isolatedFromOutside : FactStatus
  theftAct : FactStatus

/-- 《法释〔2013〕8号》第3条第2款：“非法进入供他人家庭生活，与外界相对隔离的住所盗窃的，应当认定为‘入户盗窃’。” -/
@[legal_model] def evaluateBurglary :
    LegalModel (BurglaryFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_8" "最高人民法院、最高人民检察院关于办理盗窃刑事案件适用法律若干问题的解释",
        "2013-04-04", 3, "2"⟩,
        "非法进入供他人家庭生活，与外界相对隔离的住所盗窃的，应当认定为“入户盗窃”。"⟩
     methods := [.literal]
     supporting := [
       ⟨theftConvictionRoutes.reading.source, .relatedProvision, "对应《刑法》第264条“入户盗窃”入罪路径。"⟩]
     conclusion := "须同时满足非法进入、供他人家庭生活功能、与外界相对隔离物理特征及实施盗窃四项要件。"
     scopeNote := "入户盗窃因被发现而当场使用暴力或以暴力相威胁的，另依《刑法》第269条及抢劫解释评价。"
     externalFacts := ["进入方式合法性、场所家庭生活用途、与外界隔离程度及盗窃行为。"] },
   fun b =>
     (b.illegalEntry.and b.familyLivingResidence).and (b.isolatedFromOutside.and b.theftAct)⟩

/-- 《法释〔2013〕8号》第3条第3款“携带凶器盗窃”的两类器械形态。 -/
@[legal_model, legal_non_action] inductive DeadlyWeaponKind where
  | stateProhibitedInstrument
  | crimePurposeDangerousInstrument
  deriving DecidableEq, Repr

@[legal_model] def deadlyWeaponKinds : LegalModel (List DeadlyWeaponKind) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_8" "最高人民法院、最高人民检察院关于办理盗窃刑事案件适用法律若干问题的解释",
        "2013-04-04", 3, "3"⟩,
        "携带枪支、爆炸物、管制刀具等国家禁止个人携带的器械盗窃，或者为了实施违法犯罪携带其他足以危害他人人身安全的器械盗窃的，应当认定为“携带凶器盗窃”。"⟩
     methods := [.literal]
     conclusion := "凶器分为国家禁止个人携带的器械与为实施违法犯罪携带的其他足以危害人身安全器械两类。"
     scopeNote := "枪支、爆炸物、管制刀具的管制范围依相关行政管理法律法规认定。" },
   [.stateProhibitedInstrument, .crimePurposeDangerousInstrument]⟩

@[legal_model] def deadlyWeaponKindTerms :
    LegalModel.EnumerationMapping deadlyWeaponKinds where
  entries := [
    ("国家禁止个人携带的器械", [.stateProhibitedInstrument]),
    ("其他足以危害他人人身安全的器械", [.crimePurposeDangerousInstrument])]

/-- “携带凶器盗窃”案情：区分国家禁止个人携带器械与一般危险器械的主观违法犯罪携带目的。 -/
@[legal_model] structure ArmedTheftFacts where
  carriesStateProhibitedWeapon : FactStatus
  carriesOtherDangerousInstrument : FactStatus
  forIllegalOrCriminalPurpose : FactStatus
  theftAct : FactStatus

/-- 《法释〔2013〕8号》第3条第3款“携带凶器盗窃”判定：国家禁止个人携带器械无须另证携带目的，其他危险器械须以“为了实施违法犯罪”为要件。 -/
@[legal_model] def evaluateArmedTheft :
    LegalModel (ArmedTheftFacts → FactStatus) :=
  ⟨{ source := deadlyWeaponKinds.reading.source
     methods := [.literal, .systematic]
     supporting := [
       ⟨theftConvictionRoutes.reading.source, .relatedProvision, "对应《刑法》第264条“携带凶器盗窃”入罪路径。"⟩]
     conclusion := "实施盗窃时，携带国家禁止个人携带器械直接成立携带凶器盗窃；携带其他足以危害人身安全器械须同时确证为了实施违法犯罪目的。"
     scopeNote := "仅评价尚未向被害人显示或使用凶器的盗窃情形；当场使用或显示凶器压制反抗的归抢劫罪。"
     externalFacts := ["所携器械管制属性、人身危害性及携带该器械的主观目的。"] },
   fun a =>
     a.theftAct.and
       (a.carriesStateProhibitedWeapon.or
         (a.carriesOtherDangerousInstrument.and a.forIllegalOrCriminalPurpose))⟩

/-- 《法释〔2013〕8号》第3条第4款“扒窃”事实要件。 -/
@[legal_model] structure PickpocketingFacts where
  inPublicPlace : FactStatus
  onPublicTransport : FactStatus
  carriedOnVictimPerson : FactStatus
  theftAct : FactStatus

/-- 《法释〔2013〕8号》第3条第4款：“在公共场所或者公共交通工具上盗窃他人随身携带的财物的，应当认定为‘扒窃’。” -/
@[legal_model] def evaluatePickpocketing :
    LegalModel (PickpocketingFacts → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_8" "最高人民法院、最高人民检察院关于办理盗窃刑事案件适用法律若干问题的解释",
        "2013-04-04", 3, "4"⟩,
        "在公共场所或者公共交通工具上盗窃他人随身携带的财物的，应当认定为“扒窃”。"⟩
     methods := [.literal]
     supporting := [
       ⟨theftConvictionRoutes.reading.source, .relatedProvision, "对应《刑法》第264条“扒窃”入罪路径。"⟩]
     conclusion := "须处于公共场所或公共交通工具二者之一，且盗窃对象须为他人随身携带的财物。"
     scopeNote := "非随身携带（如脱离被害人贴身占有的托运行李舱财物）不适用扒窃条款。"
     externalFacts := ["案发空间公共属性及财物是否处于被害人随身携带状态。"] },
   fun p =>
     p.theftAct.and ((p.inPublicPlace.or p.onPublicTransport).and p.carriedOnVictimPerson)⟩

/-! ### 第一部分核心定理：自由刑边界、地方数额标准合法性与四类特殊路径充要刻画 -/

/-- 第264条三档自由刑月数边界与严格递增阶梯核验。 -/
theorem theftTier_custodial_bounds_characterization :
    theftTierCustodialBounds.expected .basic = (0, some 36) ∧
    theftTierCustodialBounds.expected .hugeOrSerious = (36, some 120) ∧
    theftTierCustodialBounds.expected .especiallyHugeOrSerious = (120, none) ∧
    (theftTierCustodialBounds.expected .basic).1 <
      (theftTierCustodialBounds.expected .hugeOrSerious).1 ∧
    (theftTierCustodialBounds.expected .hugeOrSerious).1 <
      (theftTierCustodialBounds.expected .especiallyHugeOrSerious).1 := by
  decide

/-- 《法释〔2013〕8号》第1条地方执行数额标准合法性的充要条件。 -/
theorem regionalThresholds_valid_iff (r : RegionalTheftThresholds) :
    validateRegionalThresholds.expected r = .established ↔
      r.approvedBySpcAndSpp = .established ∧
      100_000 ≤ r.largerFloorFen ∧ r.largerFloorFen ≤ 300_000 ∧
      3_000_000 ≤ r.hugeFloorFen ∧ r.hugeFloorFen ≤ 10_000_000 ∧
      30_000_000 ≤ r.especiallyHugeFloorFen ∧ r.especiallyHugeFloorFen ≤ 50_000_000 := by
  unfold validateRegionalThresholds
  dsimp only
  rw [both]
  constructor
  · intro ⟨hApp, hBands⟩
    by_cases hb :
        100_000 ≤ r.largerFloorFen ∧ r.largerFloorFen ≤ 300_000 ∧
        3_000_000 ≤ r.hugeFloorFen ∧ r.hugeFloorFen ≤ 10_000_000 ∧
        30_000_000 ≤ r.especiallyHugeFloorFen ∧ r.especiallyHugeFloorFen ≤ 50_000_000
    · exact ⟨hApp, hb⟩
    · simp [decide_eq_false hb, FactStatus.ofBool] at hBands
  · intro ⟨hApp, hb⟩
    exact ⟨hApp, by simp [decide_eq_true hb, FactStatus.ofBool]⟩

/-- 任意合法地方标准的六级全额/半额阈值严格分离定理（`50%较大 < 100%较大 < 50%巨大 < 100%巨大 < 50%特别巨大 < 100%特别巨大` 绝不倒挂重叠），附《法释〔2013〕8号》第1条全部六个端点±1分与批准要件边界。 -/
theorem regionalThresholds_strict_six_level_separation :
    (∀ r : RegionalTheftThresholds,
      validateRegionalThresholds.expected r = .established →
        0 < r.largerFloorFen ∧
        2 * r.largerFloorFen < r.hugeFloorFen ∧
        2 * r.hugeFloorFen < r.especiallyHugeFloorFen) ∧
    validateRegionalThresholds.expected ⟨99_999, 3_000_000, 30_000_000, .established⟩ = .negated ∧
    validateRegionalThresholds.expected ⟨100_000, 3_000_000, 30_000_000, .established⟩ = .established ∧
    validateRegionalThresholds.expected ⟨300_000, 10_000_000, 50_000_000, .established⟩ = .established ∧
    validateRegionalThresholds.expected ⟨300_001, 3_000_000, 30_000_000, .established⟩ = .negated ∧
    validateRegionalThresholds.expected ⟨100_000, 2_999_999, 30_000_000, .established⟩ = .negated ∧
    validateRegionalThresholds.expected ⟨100_000, 10_000_001, 30_000_000, .established⟩ = .negated ∧
    validateRegionalThresholds.expected ⟨100_000, 3_000_000, 29_999_999, .established⟩ = .negated ∧
    validateRegionalThresholds.expected ⟨100_000, 3_000_000, 50_000_001, .established⟩ = .negated ∧
    validateRegionalThresholds.expected ⟨100_000, 3_000_000, 30_000_000, .negated⟩ = .negated := by
  refine ⟨?_, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩
  intro r hValid
  rw [regionalThresholds_valid_iff] at hValid
  omega

/-- “多次盗窃”充要刻画与2次/3次及二年窗口边界核验。 -/
theorem repeatedTheft_iff_and_count_boundaries :
    (∀ (w : FactStatus) (n : Nat),
      evaluateRepeatedTheft.expected w n = .established ↔ w = .established ∧ 3 ≤ n) ∧
    evaluateRepeatedTheft.expected .established 2 = .negated ∧
    evaluateRepeatedTheft.expected .established 3 = .established ∧
    evaluateRepeatedTheft.expected .negated 3 = .negated ∧
    evaluateRepeatedTheft.expected .undetermined 2 = .negated := by
  refine ⟨?_, by decide, by decide, by decide, by decide⟩
  intro w n
  unfold evaluateRepeatedTheft
  dsimp only
  rw [both]
  constructor
  · intro ⟨hw, hn⟩
    by_cases h : 3 ≤ n
    · exact ⟨hw, h⟩
    · simp [decide_eq_false h, FactStatus.ofBool] at hn
  · intro ⟨hw, h⟩
    exact ⟨hw, by simp [decide_eq_true h, FactStatus.ofBool]⟩

/-- “入户盗窃”四要件累积充要刻画：任缺家庭生活用途、相对隔离特征或非法进入均不构成入户盗窃。 -/
theorem burglary_conjunctive_elements_iff (b : BurglaryFacts) :
    evaluateBurglary.expected b = .established ↔
      b.illegalEntry = .established ∧
      b.familyLivingResidence = .established ∧
      b.isolatedFromOutside = .established ∧
      b.theftAct = .established := by
  unfold evaluateBurglary
  dsimp only
  simp only [both, and_assoc]

/-- “携带凶器盗窃”双轨区分定理：国家禁止携带器械免证违法犯罪携带目的，其他危险器械严格以违法犯罪目的为必要条件。 -/
theorem armedTheft_bifurcation_iff :
    (∀ a : ArmedTheftFacts,
      evaluateArmedTheft.expected a = .established ↔
        a.theftAct = .established ∧
        (a.carriesStateProhibitedWeapon = .established ∨
          (a.carriesOtherDangerousInstrument = .established ∧
            a.forIllegalOrCriminalPurpose = .established))) ∧
    evaluateArmedTheft.expected ⟨.established, .negated, .negated, .established⟩ = .established ∧
    evaluateArmedTheft.expected ⟨.negated, .established, .negated, .established⟩ = .negated ∧
    evaluateArmedTheft.expected ⟨.negated, .established, .established, .established⟩ = .established := by
  refine ⟨?_, by decide, by decide, by decide⟩
  intro a
  unfold evaluateArmedTheft
  dsimp only
  simp only [both, either]

/-- “扒窃”空间与贴身对象充要刻画：公共场所或公共交通工具择一满足空间要件，但脱离随身携带的财物不构成扒窃。 -/
theorem pickpocketing_location_and_onPerson_iff :
    (∀ p : PickpocketingFacts,
      evaluatePickpocketing.expected p = .established ↔
        p.theftAct = .established ∧
        (p.inPublicPlace = .established ∨ p.onPublicTransport = .established) ∧
        p.carriedOnVictimPerson = .established) ∧
    evaluatePickpocketing.expected ⟨.established, .negated, .negated, .established⟩ = .negated ∧
    evaluatePickpocketing.expected ⟨.negated, .established, .established, .established⟩ = .established := by
  refine ⟨?_, by decide, by decide⟩
  intro p
  unfold evaluatePickpocketing
  dsimp only
  simp only [both, either]

/-! ## 二、《法释〔2013〕8号》第2条半额入罪、第6条半额升档与第264条三档完整评价 -/

/-- 《法释〔2013〕8号》第2条将“数额较大”标准按百分之五十确定的八类法定情形。 -/
@[legal_model, legal_non_action] inductive HalfThresholdFactor where
  | priorTheftCriminalPenalty
  | priorTheftAdminPenaltyWithinOneYear
  | organizeOrControlMinor
  | theftDuringEmergencyAtScene
  | theftFromVulnerablePerson
  | theftFromHospitalPatientOrRelative
  | theftOfDisasterOrReliefFunds
  | theftCausingSeriousConsequences
  deriving DecidableEq, Repr

@[legal_model] def halfThresholdFactors : LegalModel (List HalfThresholdFactor) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_8" "最高人民法院、最高人民检察院关于办理盗窃刑事案件适用法律若干问题的解释",
        "2013-04-04", 2, "1"⟩,
        "盗窃公私财物，具有下列情形之一的，“数额较大”的标准可以按照前条规定标准的百分之五十确定：\n（一）曾因盗窃受过刑事处罚的；\n（二）一年内曾因盗窃受过行政处罚的；\n（三）组织、控制未成年人盗窃的；\n（四）自然灾害、事故灾害、社会安全事件等突发事件期间，在事件发生地盗窃的；\n（五）盗窃残疾人、孤寡老人、丧失劳动能力人的财物的；\n（六）在医院盗窃病人或者其亲友财物的；\n（七）盗窃救灾、抢险、防汛、优抚、扶贫、移民、救济款物的；\n（八）因盗窃造成严重后果的。"⟩
     methods := [.literal]
     conclusion := "第2条列明八项从严入罪事由，符合任一情形时“数额较大”入罪门槛折半。"
     scopeNote := "第2项“一年内”按自然年期间由外部核定输入，不按固定365日近似。" },
   [.priorTheftCriminalPenalty,
    .priorTheftAdminPenaltyWithinOneYear,
    .organizeOrControlMinor,
    .theftDuringEmergencyAtScene,
    .theftFromVulnerablePerson,
    .theftFromHospitalPatientOrRelative,
    .theftOfDisasterOrReliefFunds,
    .theftCausingSeriousConsequences]⟩

@[legal_model] def halfThresholdFactorTerms :
    LegalModel.EnumerationMapping halfThresholdFactors where
  entries := [
    ("曾因盗窃受过刑事处罚", [.priorTheftCriminalPenalty]),
    ("一年内曾因盗窃受过行政处罚", [.priorTheftAdminPenaltyWithinOneYear]),
    ("组织、控制未成年人盗窃", [.organizeOrControlMinor]),
    ("突发事件期间，在事件发生地盗窃", [.theftDuringEmergencyAtScene]),
    ("残疾人、孤寡老人、丧失劳动能力人", [.theftFromVulnerablePerson]),
    ("在医院盗窃病人或者其亲友财物", [.theftFromHospitalPatientOrRelative]),
    ("救济款物", [.theftOfDisasterOrReliefFunds]),
    ("因盗窃造成严重后果", [.theftCausingSeriousConsequences])]

/-- 《法释〔2013〕8号》第2条：八项情形任一确证即激活“数额较大”百分之五十标准。 -/
@[legal_model] def evalHalfEntryEligibility :
    LegalModel ((HalfThresholdFactor → FactStatus) → FactStatus) :=
  ⟨{ source := halfThresholdFactors.reading.source
     methods := [.literal]
     conclusion := "八项法定情形取三值析取，任一确证即可适用百分之五十“数额较大”标准。"
     scopeNote := "仅针对基本档入罪数额折半；能否适用巨大/特别巨大折半升档另受第6条限制。" },
   fun fs =>
     (((fs .priorTheftCriminalPenalty).or (fs .priorTheftAdminPenaltyWithinOneYear)).or
      ((fs .organizeOrControlMinor).or (fs .theftDuringEmergencyAtScene))).or
     (((fs .theftFromVulnerablePerson).or (fs .theftFromHospitalPatientOrRelative)).or
      ((fs .theftOfDisasterOrReliefFunds).or (fs .theftCausingSeriousConsequences)))⟩

/-- 《法释〔2013〕8号》第6条：严格限定第2条第3项至第8项之一，或者入户盗窃、携带凶器盗窃，方可激活“数额巨大/特别巨大”百分之五十升档（排除第2条第1、2项前科与行政处罚，亦不包含单纯多次盗窃、扒窃）。 -/
@[legal_model] def evalArt6HalfEscalationFactor :
    LegalModel ((HalfThresholdFactor → FactStatus) → FactStatus → FactStatus → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_8" "最高人民法院、最高人民检察院关于办理盗窃刑事案件适用法律若干问题的解释",
        "2013-04-04", 6, "1"⟩,
        "盗窃公私财物，具有本解释第二条第三项至第八项规定情形之一，或者入户盗窃、携带凶器盗窃，数额达到本解释第一条规定的“数额巨大”、“数额特别巨大”百分之五十的，可以分别认定为刑法第二百六十四条规定的“其他严重情节”或者“其他特别严重情节”。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨halfThresholdFactors.reading.source, .relatedProvision, "仅援引第2条第3项至第8项，明确排除第1项、第2项。"⟩,
       ⟨theftConvictionRoutes.reading.source, .relatedProvision, "认定为《刑法》第264条“其他严重情节”或“其他特别严重情节”。"⟩]
     conclusion := "仅当具备第2条第3至8项之一，或构成入户盗窃、携带凶器盗窃时，达到巨大或特别巨大50%数额方可升档。"
     scopeNote := "单纯具备第2条第1、2项前科/行政处罚，或单纯多次盗窃、扒窃而无上述情形的，须达100%巨大/特别巨大标准或另有其他法定严重情节方可升档。" },
   fun fs burglary armedTheft =>
     (((fs .organizeOrControlMinor).or (fs .theftDuringEmergencyAtScene)).or
      ((fs .theftFromVulnerablePerson).or (fs .theftFromHospitalPatientOrRelative))).or
     (((fs .theftOfDisasterOrReliefFunds).or (fs .theftCausingSeriousConsequences)).or
      (burglary.or armedTheft))⟩

/-- 既遂盗窃完整评价案情（以整数分表示盗窃数额）。 -/
@[legal_model] structure CompletedTheftFacts where
  theftAct : FactStatus
  stolenFen : Nat
  repeatedTheft : FactStatus
  burglary : FactStatus
  armedTheft : FactStatus
  pickpocketing : FactStatus
  halfFactors : HalfThresholdFactor → FactStatus
  otherSeriousPlot : FactStatus
  otherEspeciallySeriousPlot : FactStatus

/-- 《刑法》第264条联读《法释〔2013〕8号》第1、2、3、6条的盗窃既遂定罪与三档量刑核定。
50%折算统一采用整数交叉相乘：`largerFloorFen ≤ 2 * stolenFen`、`hugeFloorFen ≤ 2 * stolenFen`、`especiallyHugeFloorFen ≤ 2 * stolenFen`。 -/
@[legal_model] def evaluateCompletedTheft :
    LegalModel (RegionalTheftThresholds → CompletedTheftFacts → FactStatus × Option TheftSentencingTier) :=
  ⟨{ source := theftConvictionRoutes.reading.source
     methods := [.literal, .systematic]
     supporting := [
       ⟨validateRegionalThresholds.reading.source, .authoritativeInterpretation, "三档数额标准依第1条核定。"⟩,
       ⟨halfThresholdFactors.reading.source, .authoritativeInterpretation, "具备八类情形之一时“数额较大”按50%确定。"⟩,
       ⟨evalArt6HalfEscalationFactor.reading.source, .authoritativeInterpretation, "具备第2条第3至8项或入户、携凶时，达巨大/特别巨大50%分别升入第二、三档。"⟩]
     conclusion := "确证实施盗窃且满足全额较大、半额较大、多次、入户、携凶、扒窃任一路径即定罪；定罪后按特别巨大/特别严重情节、巨大/严重情节、基本档自高向低核定量刑幅度。"
     scopeNote := "涉及第8条家庭成员近亲属谅解出罪或第7条轻微不起诉的，另经专门出罪与程序门禁核定。"
     assumptions := ["全部数额以分计量，50%门槛以2倍盗窃额与基准额整数比较精确判定。"]
     externalFacts := ["核定盗窃数额、特殊行为方式、八类从严事由及其他严重/特别严重情节。"] },
   fun r f =>
     let stdLarger := FactStatus.ofBool (decide (r.largerFloorFen ≤ f.stolenFen))
     let halfLarger := (evalHalfEntryEligibility.expected f.halfFactors).and
       (FactStatus.ofBool (decide (r.largerFloorFen ≤ 2 * f.stolenFen)))
     let specialRoute := (f.repeatedTheft.or f.burglary).or (f.armedTheft.or f.pickpocketing)
     let convicted := f.theftAct.and ((stdLarger.or halfLarger).or specialRoute)
     let art6Factor := evalArt6HalfEscalationFactor.expected f.halfFactors f.burglary f.armedTheft
     let espHuge :=
       (FactStatus.ofBool (decide (r.especiallyHugeFloorFen ≤ f.stolenFen))).or
         ((art6Factor.and (FactStatus.ofBool (decide (r.especiallyHugeFloorFen ≤ 2 * f.stolenFen)))).or
           f.otherEspeciallySeriousPlot)
     let huge :=
       (FactStatus.ofBool (decide (r.hugeFloorFen ≤ f.stolenFen))).or
         ((art6Factor.and (FactStatus.ofBool (decide (r.hugeFloorFen ≤ 2 * f.stolenFen)))).or
           f.otherSeriousPlot)
     let tier :=
       if espHuge = .established then some TheftSentencingTier.especiallyHugeOrSerious
       else if huge = .established then some .hugeOrSerious
       else some .basic
     if convicted = .established then (.established, tier) else (convicted, none)⟩

/-! ### 第二部分核心定理：第2条与第6条不对称结构、三档充要条件、单调性与±1分边界 -/

/-- 第2条半额入罪与第6条半额升档的不对称性定理：
第1、2项（盗窃刑罚前科、1年内盗窃行政处罚）激活第2条半额入罪，但严格不激活第6条半额升档；第3至8项及入户盗窃、携带凶器盗窃激活第6条半额升档。 -/
theorem halfEntry_vs_art6Escalation_asymmetry :
    (∀ fs : HalfThresholdFactor → FactStatus,
      evalHalfEntryEligibility.expected fs = .established ↔
        fs .priorTheftCriminalPenalty = .established ∨
        fs .priorTheftAdminPenaltyWithinOneYear = .established ∨
        fs .organizeOrControlMinor = .established ∨
        fs .theftDuringEmergencyAtScene = .established ∨
        fs .theftFromVulnerablePerson = .established ∨
        fs .theftFromHospitalPatientOrRelative = .established ∨
        fs .theftOfDisasterOrReliefFunds = .established ∨
        fs .theftCausingSeriousConsequences = .established) ∧
    (∀ (fs : HalfThresholdFactor → FactStatus) (burg armed : FactStatus),
      evalArt6HalfEscalationFactor.expected fs burg armed = .established ↔
        fs .organizeOrControlMinor = .established ∨
        fs .theftDuringEmergencyAtScene = .established ∨
        fs .theftFromVulnerablePerson = .established ∨
        fs .theftFromHospitalPatientOrRelative = .established ∨
        fs .theftOfDisasterOrReliefFunds = .established ∨
        fs .theftCausingSeriousConsequences = .established ∨
        burg = .established ∨
        armed = .established) ∧
    (let onlyPriorCrim : HalfThresholdFactor → FactStatus :=
       fun k => if k = .priorTheftCriminalPenalty then .established else .negated
     let onlyPriorAdmin : HalfThresholdFactor → FactStatus :=
       fun k => if k = .priorTheftAdminPenaltyWithinOneYear then .established else .negated
     evalHalfEntryEligibility.expected onlyPriorCrim = .established ∧
     evalArt6HalfEscalationFactor.expected onlyPriorCrim .negated .negated = .negated ∧
     evalHalfEntryEligibility.expected onlyPriorAdmin = .established ∧
     evalArt6HalfEscalationFactor.expected onlyPriorAdmin .negated .negated = .negated) := by
  refine ⟨?_, ?_, by decide⟩
  · intro fs
    unfold evalHalfEntryEligibility
    dsimp only
    simp only [either, or_assoc]
  · intro fs burg armed
    unfold evalArt6HalfEscalationFactor
    dsimp only
    simp only [either, or_assoc]

/-- 第264条盗窃既遂入罪的完整充要条件（覆盖全额较大、50%半额较大及四类特殊盗窃路径）。 -/
theorem completedTheft_convicted_iff (r : RegionalTheftThresholds) (f : CompletedTheftFacts) :
    (evaluateCompletedTheft.expected r f).1 = .established ↔
      f.theftAct = .established ∧
      (r.largerFloorFen ≤ f.stolenFen ∨
        (evalHalfEntryEligibility.expected f.halfFactors = .established ∧
          r.largerFloorFen ≤ 2 * f.stolenFen) ∨
        f.repeatedTheft = .established ∨
        f.burglary = .established ∨
        f.armedTheft = .established ∨
        f.pickpocketing = .established) := by
  unfold evaluateCompletedTheft
  dsimp only
  have hBool1 : FactStatus.ofBool (decide (r.largerFloorFen ≤ f.stolenFen)) = .established ↔
      r.largerFloorFen ≤ f.stolenFen := by
    by_cases h : r.largerFloorFen ≤ f.stolenFen <;> simp [h, FactStatus.ofBool]
  have hBool2 : FactStatus.ofBool (decide (r.largerFloorFen ≤ 2 * f.stolenFen)) = .established ↔
      r.largerFloorFen ≤ 2 * f.stolenFen := by
    by_cases h : r.largerFloorFen ≤ 2 * f.stolenFen <;> simp [h, FactStatus.ofBool]
  split
  · rename_i hConv
    simp only [both, either, hBool1, hBool2, or_assoc] at hConv
    constructor
    · intro _; exact hConv
    · intro _
      split
      · rfl
      · split <;> rfl
  · rename_i hNotConv
    constructor
    · intro h; exact False.elim (hNotConv h)
    · intro hRhs
      exfalso
      apply hNotConv
      simp only [both, either, hBool1, hBool2, or_assoc]
      exact hRhs

/-- 第264条第三档（10年以上有期徒刑或无期徒刑）判定的完整充要条件。 -/
theorem completedTheft_especiallyHuge_iff (r : RegionalTheftThresholds) (f : CompletedTheftFacts) :
    evaluateCompletedTheft.expected r f = (.established, some .especiallyHugeOrSerious) ↔
      (evaluateCompletedTheft.expected r f).1 = .established ∧
      (r.especiallyHugeFloorFen ≤ f.stolenFen ∨
        (evalArt6HalfEscalationFactor.expected f.halfFactors f.burglary f.armedTheft = .established ∧
          r.especiallyHugeFloorFen ≤ 2 * f.stolenFen) ∨
        f.otherEspeciallySeriousPlot = .established) := by
  have hBoolEsp : FactStatus.ofBool (decide (r.especiallyHugeFloorFen ≤ f.stolenFen)) = .established ↔
      r.especiallyHugeFloorFen ≤ f.stolenFen := by
    by_cases h : r.especiallyHugeFloorFen ≤ f.stolenFen <;> simp [h, FactStatus.ofBool]
  have hBoolHalfEsp : FactStatus.ofBool (decide (r.especiallyHugeFloorFen ≤ 2 * f.stolenFen)) = .established ↔
      r.especiallyHugeFloorFen ≤ 2 * f.stolenFen := by
    by_cases h : r.especiallyHugeFloorFen ≤ 2 * f.stolenFen <;> simp [h, FactStatus.ofBool]
  unfold evaluateCompletedTheft
  dsimp only
  split
  · rename_i hConv
    split
    · rename_i hEsp
      simp only [either, both, hBoolEsp, hBoolHalfEsp] at hEsp
      constructor
      · intro _; exact ⟨rfl, hEsp⟩
      · intro _; rfl
    · rename_i hNotEsp
      constructor
      · intro h
        exfalso
        split at h <;> exact absurd (Prod.mk.inj h).2 (by decide)
      · intro ⟨_, hRhs⟩
        exfalso
        apply hNotEsp
        simp only [either, both, hBoolEsp, hBoolHalfEsp]
        exact hRhs
  · rename_i hNotConv
    constructor
    · intro h; exact absurd (Prod.mk.inj h).2 (by decide)
    · intro ⟨h1, _⟩; exact False.elim (hNotConv h1)

/-- 第264条第二档（3年以上10年以下有期徒刑）判定的完整充要条件。 -/
theorem completedTheft_hugeOrSerious_iff (r : RegionalTheftThresholds) (f : CompletedTheftFacts) :
    evaluateCompletedTheft.expected r f = (.established, some .hugeOrSerious) ↔
      (evaluateCompletedTheft.expected r f).1 = .established ∧
      ¬(r.especiallyHugeFloorFen ≤ f.stolenFen ∨
        (evalArt6HalfEscalationFactor.expected f.halfFactors f.burglary f.armedTheft = .established ∧
          r.especiallyHugeFloorFen ≤ 2 * f.stolenFen) ∨
        f.otherEspeciallySeriousPlot = .established) ∧
      (r.hugeFloorFen ≤ f.stolenFen ∨
        (evalArt6HalfEscalationFactor.expected f.halfFactors f.burglary f.armedTheft = .established ∧
          r.hugeFloorFen ≤ 2 * f.stolenFen) ∨
        f.otherSeriousPlot = .established) := by
  have hBoolEsp : FactStatus.ofBool (decide (r.especiallyHugeFloorFen ≤ f.stolenFen)) = .established ↔
      r.especiallyHugeFloorFen ≤ f.stolenFen := by
    by_cases h : r.especiallyHugeFloorFen ≤ f.stolenFen <;> simp [h, FactStatus.ofBool]
  have hBoolHalfEsp : FactStatus.ofBool (decide (r.especiallyHugeFloorFen ≤ 2 * f.stolenFen)) = .established ↔
      r.especiallyHugeFloorFen ≤ 2 * f.stolenFen := by
    by_cases h : r.especiallyHugeFloorFen ≤ 2 * f.stolenFen <;> simp [h, FactStatus.ofBool]
  have hBoolHuge : FactStatus.ofBool (decide (r.hugeFloorFen ≤ f.stolenFen)) = .established ↔
      r.hugeFloorFen ≤ f.stolenFen := by
    by_cases h : r.hugeFloorFen ≤ f.stolenFen <;> simp [h, FactStatus.ofBool]
  have hBoolHalfHuge : FactStatus.ofBool (decide (r.hugeFloorFen ≤ 2 * f.stolenFen)) = .established ↔
      r.hugeFloorFen ≤ 2 * f.stolenFen := by
    by_cases h : r.hugeFloorFen ≤ 2 * f.stolenFen <;> simp [h, FactStatus.ofBool]
  unfold evaluateCompletedTheft
  dsimp only
  split
  · rename_i hConv
    split
    · rename_i hEsp
      simp only [either, both, hBoolEsp, hBoolHalfEsp] at hEsp
      constructor
      · intro h; exact absurd (Prod.mk.inj h).2 (by decide)
      · intro ⟨_, hNot, _⟩; exact False.elim (hNot hEsp)
    · rename_i hNotEsp
      have hNotEspProp : ¬(r.especiallyHugeFloorFen ≤ f.stolenFen ∨
          (evalArt6HalfEscalationFactor.expected f.halfFactors f.burglary f.armedTheft = .established ∧
            r.especiallyHugeFloorFen ≤ 2 * f.stolenFen) ∨
          f.otherEspeciallySeriousPlot = .established) := by
        intro hc
        apply hNotEsp
        simp only [either, both, hBoolEsp, hBoolHalfEsp]
        exact hc
      split
      · rename_i hHuge
        simp only [either, both, hBoolHuge, hBoolHalfHuge] at hHuge
        constructor
        · intro _; exact ⟨rfl, hNotEspProp, hHuge⟩
        · intro _; rfl
      · rename_i hNotHuge
        constructor
        · intro h; exact absurd (Prod.mk.inj h).2 (by decide)
        · intro ⟨_, _, hHugeProp⟩
          exfalso
          apply hNotHuge
          simp only [either, both, hBoolHuge, hBoolHalfHuge]
          exact hHugeProp
  · rename_i hNotConv
    constructor
    · intro h; exact absurd (Prod.mk.inj h).2 (by decide)
    · intro ⟨h1, _⟩; exact False.elim (hNotConv h1)

/-- 盗窃数额单调性定理与全额/半额交叉相乘±1分边界核验（含奇数分基准下交叉相乘防截断验证，以及前科在50%巨大数额处不升档对照）。 -/
theorem completedTheft_amount_monotonicity_and_fen_boundaries :
    let stdR : RegionalTheftThresholds := ⟨100_000, 3_000_000, 30_000_000, .established⟩
    let oddR : RegionalTheftThresholds := ⟨100_001, 3_000_000, 30_000_000, .established⟩
    let noFactor : HalfThresholdFactor → FactStatus := fun _ => .negated
    let priorCrimOnly : HalfThresholdFactor → FactStatus :=
      fun k => if k = .priorTheftCriminalPenalty then .established else .negated
    let minorControl : HalfThresholdFactor → FactStatus :=
      fun k => if k = .organizeOrControlMinor then .established else .negated
    let mkCase := fun (fen : Nat) (burg : FactStatus) (fs : HalfThresholdFactor → FactStatus) =>
      CompletedTheftFacts.mk .established fen .negated burg .negated .negated fs .negated .negated
    -- 数额单调性：其他案情不变，数额增加不会使已定罪案件出罪，也不会使第三档退回低档
    (∀ (r : RegionalTheftThresholds) (f : CompletedTheftFacts) (higherFen : Nat),
      f.stolenFen ≤ higherFen →
      ((evaluateCompletedTheft.expected r f).1 = .established →
        (evaluateCompletedTheft.expected r { f with stolenFen := higherFen }).1 = .established) ∧
      (evaluateCompletedTheft.expected r f = (.established, some .especiallyHugeOrSerious) →
        evaluateCompletedTheft.expected r { f with stolenFen := higherFen } =
          (.established, some .especiallyHugeOrSerious))) ∧
    -- 标准1000元/3万元/30万元全额±1分边界
    evaluateCompletedTheft.expected stdR (mkCase 99_999 .negated noFactor) = (.negated, none) ∧
    evaluateCompletedTheft.expected stdR (mkCase 100_000 .negated noFactor) = (.established, some .basic) ∧
    evaluateCompletedTheft.expected stdR (mkCase 2_999_999 .negated noFactor) = (.established, some .basic) ∧
    evaluateCompletedTheft.expected stdR (mkCase 3_000_000 .negated noFactor) = (.established, some .hugeOrSerious) ∧
    evaluateCompletedTheft.expected stdR (mkCase 29_999_999 .negated noFactor) = (.established, some .hugeOrSerious) ∧
    evaluateCompletedTheft.expected stdR (mkCase 30_000_000 .negated noFactor) =
      (.established, some .especiallyHugeOrSerious) ∧
    -- 第2条50%半额入罪±1分边界（含奇数100,001分基准：50,000分即2倍=100,000分不入罪，50,001分入罪）
    evaluateCompletedTheft.expected stdR (mkCase 49_999 .negated priorCrimOnly) = (.negated, none) ∧
    evaluateCompletedTheft.expected stdR (mkCase 50_000 .negated priorCrimOnly) = (.established, some .basic) ∧
    evaluateCompletedTheft.expected oddR (mkCase 50_000 .negated priorCrimOnly) = (.negated, none) ∧
    evaluateCompletedTheft.expected oddR (mkCase 50_001 .negated priorCrimOnly) = (.established, some .basic) ∧
    -- 第6条50%半额升档对照：1.5万元（巨大50%）下，仅具盗窃刑罚前科仍留基本档，而组织未成年人或入户盗窃升入第二档；15万元升入第三档
    evaluateCompletedTheft.expected stdR (mkCase 1_500_000 .negated priorCrimOnly) = (.established, some .basic) ∧
    evaluateCompletedTheft.expected stdR (mkCase 1_499_999 .negated minorControl) = (.established, some .basic) ∧
    evaluateCompletedTheft.expected stdR (mkCase 1_500_000 .negated minorControl) =
      (.established, some .hugeOrSerious) ∧
    evaluateCompletedTheft.expected stdR (mkCase 1_500_000 .established noFactor) =
      (.established, some .hugeOrSerious) ∧
    evaluateCompletedTheft.expected stdR (mkCase 14_999_999 .established noFactor) =
      (.established, some .hugeOrSerious) ∧
    evaluateCompletedTheft.expected stdR (mkCase 15_000_000 .established noFactor) =
      (.established, some .especiallyHugeOrSerious) := by
  refine ⟨?_, by decide, by decide, by decide, by decide, by decide, by decide,
    by decide, by decide, by decide, by decide, by decide, by decide, by decide,
    by decide, by decide, by decide⟩
  intro r f higherFen hLe
  constructor
  · intro hConv
    rw [completedTheft_convicted_iff] at hConv ⊢
    dsimp only
    rcases hConv with ⟨hAct, hRoute⟩
    refine ⟨hAct, ?_⟩
    rcases hRoute with h1 | ⟨hHalf, h2⟩ | h3 | h4 | h5 | h6
    · exact Or.inl (by omega)
    · exact Or.inr (Or.inl ⟨hHalf, by omega⟩)
    · exact Or.inr (Or.inr (Or.inl h3))
    · exact Or.inr (Or.inr (Or.inr (Or.inl h4)))
    · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl h5))))
    · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr h6))))
  · intro hEsp
    rw [completedTheft_especiallyHuge_iff] at hEsp ⊢
    rcases hEsp with ⟨hConv, hTier⟩
    have hConv' : (evaluateCompletedTheft.expected r { f with stolenFen := higherFen }).1 = .established := by
      rw [completedTheft_convicted_iff] at hConv ⊢
      dsimp only
      rcases hConv with ⟨hAct, hRoute⟩
      refine ⟨hAct, ?_⟩
      rcases hRoute with h1 | ⟨hHalf, h2⟩ | h3 | h4 | h5 | h6
      · exact Or.inl (by omega)
      · exact Or.inr (Or.inl ⟨hHalf, by omega⟩)
      · exact Or.inr (Or.inr (Or.inl h3))
      · exact Or.inr (Or.inr (Or.inr (Or.inl h4)))
      · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl h5))))
      · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr h6))))
    refine ⟨hConv', ?_⟩
    dsimp only
    rcases hTier with h1 | ⟨hArt6, h2⟩ | h3
    · exact Or.inl (by omega)
    · exact Or.inr (Or.inl ⟨hArt6, by omega⟩)
    · exact Or.inr (Or.inr h3)

/-! ## 三、《法释〔2013〕8号》第7、8、9、12条从宽不起诉、家庭近亲属出罪、馆藏文物与未遂门禁 -/

/-- 《法释〔2013〕8号》第7条基本档轻微不起诉或免予刑事处罚的四项从宽事由。 -/
@[legal_model, legal_non_action] inductive MinorPlotLeniencyGround where
  | statutoryLeniency
  | minorShareNonPrincipal
  | victimForgiveness
  | otherMinorLowHarm
  deriving DecidableEq, Repr

@[legal_model] def minorPlotLeniencyGrounds : LegalModel (List MinorPlotLeniencyGround) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_8" "最高人民法院、最高人民检察院关于办理盗窃刑事案件适用法律若干问题的解释",
        "2013-04-04", 7, "1"⟩,
        "盗窃公私财物数额较大，行为人认罪、悔罪，退赃、退赔，且具有下列情形之一，情节轻微的，可以不起诉或者免予刑事处罚；必要时，由有关部门予以行政处罚：\n（一）具有法定从宽处罚情节的；\n（二）没有参与分赃或者获赃较少且不是主犯的；\n（三）被害人谅解的；\n（四）其他情节轻微、危害不大的。"⟩
     methods := [.literal]
     conclusion := "第7条列出四项择一适用的从宽事由，作为数额较大档不起诉或免罚的必要条件之一。"
     scopeNote := "仅适用于“盗窃公私财物数额较大”基本档，不适用于数额巨大或数额特别巨大档。" },
   [.statutoryLeniency, .minorShareNonPrincipal, .victimForgiveness, .otherMinorLowHarm]⟩

@[legal_model] def minorPlotLeniencyGroundTerms :
    LegalModel.EnumerationMapping minorPlotLeniencyGrounds where
  entries := [
    ("法定从宽处罚情节", [.statutoryLeniency]),
    ("获赃较少且不是主犯", [.minorShareNonPrincipal]),
    ("被害人谅解", [.victimForgiveness]),
    ("其他情节轻微、危害不大", [.otherMinorLowHarm])]

/-- 第7条不起诉或免予刑事处罚门禁输入。 -/
@[legal_model] structure Art7LeniencyFacts where
  tier : TheftSentencingTier
  pleadsGuiltyAndRepents : FactStatus
  restitutionOrCompensation : FactStatus
  minorCircumstances : FactStatus
  grounds : MinorPlotLeniencyGround → FactStatus

/-- 《法释〔2013〕8号》第7条：仅在基本档（`.basic`）且同时满足认罪悔罪、退赃退赔、情节轻微及四项事由之一时，方可进入不起诉或免予刑事处罚裁量门禁。 -/
@[legal_model] def evaluateArt7LeniencyGate :
    LegalModel (Art7LeniencyFacts → FactStatus) :=
  ⟨{ source := minorPlotLeniencyGrounds.reading.source
     methods := [.literal, .systematic]
     supporting := [
       ⟨theftConvictionRoutes.reading.source, .relatedProvision, "对应第264条“数额较大”基本量刑幅度。"⟩]
     conclusion := "档位限基本档，且认罪悔罪、退赃退赔、情节轻微与四项事由择一全部确证时，不起诉/免罚门禁成立。"
     scopeNote := "条文表述为“可以不起诉或者免予刑事处罚”，本模型核验进入该裁量权限的法定前置条件。"
     externalFacts := ["认罪悔罪态度、退赃退赔履行情况、情节轻微评价及四类从宽事实。"] },
   fun f =>
     let anyGround :=
       ((f.grounds .statutoryLeniency).or (f.grounds .minorShareNonPrincipal)).or
       ((f.grounds .victimForgiveness).or (f.grounds .otherMinorLowHarm))
     let eligible :=
       ((f.pleadsGuiltyAndRepents.and f.restitutionOrCompensation).and f.minorCircumstances).and
         anyGround
     if f.tier = .basic then eligible else .negated⟩

/-- 《法释〔2013〕8号》第8条特殊亲属关系范围。 -/
@[legal_model, legal_non_action] inductive FamilyTargetRelation where
  | familyMember
  | closeRelative
  deriving DecidableEq, Repr

@[legal_model] def familyTargetRelations : LegalModel (List FamilyTargetRelation) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_8" "最高人民法院、最高人民检察院关于办理盗窃刑事案件适用法律若干问题的解释",
        "2013-04-04", 8, "1"⟩,
        "偷拿家庭成员或者近亲属的财物，获得谅解的，一般可以不认为是犯罪；追究刑事责任的，应当酌情从宽。"⟩
     methods := [.literal]
     conclusion := "第8条亲属特例涵盖家庭成员与近亲属两类主体关系。"
     scopeNote := "近亲属范围参照刑事诉讼法关于夫、妻、父、母、子、女、同胞兄弟姊妹的界定。" },
   [.familyMember, .closeRelative]⟩

@[legal_model] def familyTargetRelationTerms :
    LegalModel.EnumerationMapping familyTargetRelations where
  entries := [
    ("家庭成员", [.familyMember]),
    ("近亲属", [.closeRelative])]

/-- 第8条偷拿家庭成员或者近亲属财物案情（区分亲属行为人与外部非亲属共犯）。 -/
@[legal_model] structure FamilyTheftFacts where
  actorIsFamilyMember : FactStatus
  actorIsCloseRelative : FactStatus
  obtainedForgiveness : FactStatus
  exceptionalProsecutionNeeded : FactStatus

/-- 《法释〔2013〕8号》第8条双层法律效果 `(一般不认为是犯罪出罪状态, 追责时应当酌情从宽状态)`。
外部非亲属共犯因不具备家庭成员或近亲属身份，两项均返回 `.negated`。 -/
@[legal_model] def evaluateFamilyTheftCarveOut :
    LegalModel (FamilyTheftFacts → FactStatus × FactStatus) :=
  ⟨{ source := familyTargetRelations.reading.source
     methods := [.literal, .systematic]
     supporting := [
       ⟨theftConvictionRoutes.reading.source, .relatedProvision, "作为第264条盗窃罪在家庭内部财产关系上的出罪与从宽特别规则。"⟩]
     conclusion := "行为人系家庭成员或近亲属、获得谅解且无例外追责必要时，出罪成立；未获谅解或确需例外追责时，凡属家庭成员或近亲属均适用追责酌情从宽；非亲属外部共犯两项均不适用。"
     scopeNote := "按参与人身份逐人核定，亲属行为人的个人减免事由不当然延及非亲属共犯。"
     externalFacts := ["行为人与失主的家庭成员/近亲属身份、被害人谅解及是否存在例外追责事由。"] },
   fun f =>
     let isKin := f.actorIsFamilyMember.or f.actorIsCloseRelative
     let excluded := isKin.and (f.obtainedForgiveness.and f.exceptionalProsecutionNeeded.not)
     let leniencyIfProsecuted := isKin.and excluded.not
     (excluded, leniencyIfProsecuted)⟩

/-- 《法释〔2013〕8号》第9条第1款国有馆藏文物三类等级。 -/
@[legal_model, legal_non_action] inductive StateMuseumRelicGrade where
  | generalRelic
  | grade3Relic
  | grade2OrAboveRelic
  deriving DecidableEq, Repr

@[legal_model] def stateMuseumRelicGrades : LegalModel (List StateMuseumRelicGrade) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_8" "最高人民法院、最高人民检察院关于办理盗窃刑事案件适用法律若干问题的解释",
        "2013-04-04", 9, "1"⟩,
        "盗窃国有馆藏一般文物、三级文物、二级以上文物的，应当分别认定为刑法第二百六十四条规定的“数额较大”、“数额巨大”、“数额特别巨大”。"⟩
     methods := [.literal]
     conclusion := "国有馆藏文物按一般文物、三级文物、二级以上文物三级直接对应第264条三档标准。"
     scopeNote := "民间收藏文物依第9条第3款转按第4条第1款第1项价格证明或估价数额认定。" },
   [.generalRelic, .grade3Relic, .grade2OrAboveRelic]⟩

@[legal_model] def stateMuseumRelicGradeTerms :
    LegalModel.EnumerationMapping stateMuseumRelicGrades where
  entries := [
    ("一般文物", [.generalRelic]),
    ("三级文物", [.grade3Relic]),
    ("二级以上文物", [.grade2OrAboveRelic])]

/-- 《法释〔2013〕8号》第9条第1款国有馆藏文物等级到第264条三档量刑幅度的映射。 -/
@[legal_model] def tierOfStateMuseumRelic :
    LegalModel (StateMuseumRelicGrade → TheftSentencingTier) :=
  ⟨{ source := stateMuseumRelicGrades.reading.source
     methods := [.literal]
     supporting := [
       ⟨theftConvictionRoutes.reading.source, .relatedProvision, "对应《刑法》第264条三档法定刑幅度。"⟩]
     conclusion := "盗窃国有馆藏一般文物对应基本档，三级文物对应数额巨大档，二级以上文物对应数额特别巨大档。"
     scopeNote := "多件不同等级国有馆藏文物的折算另依第9条第2款“三件同级文物可以视为一件高一级文物”处理。" },
   fun g =>
     match g with
     | .generalRelic => .basic
     | .grade3Relic => .hugeOrSerious
     | .grade2OrAboveRelic => .especiallyHugeOrSerious⟩

/-- 《法释〔2013〕8号》第12条第1款盗窃未遂依法追究刑事责任的三类法定情形。 -/
@[legal_model, legal_non_action] inductive AttemptedTheftTrigger where
  | hugeAmountTarget
  | preciousCulturalRelicTarget
  | otherSeriousCircumstances
  deriving DecidableEq, Repr

@[legal_model] def attemptedTheftTriggers : LegalModel (List AttemptedTheftTrigger) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_8" "最高人民法院、最高人民检察院关于办理盗窃刑事案件适用法律若干问题的解释",
        "2013-04-04", 12, "1"⟩,
        "盗窃未遂，具有下列情形之一的，应当依法追究刑事责任：\n（一）以数额巨大的财物为盗窃目标的；\n（二）以珍贵文物为盗窃目标的；\n（三）其他情节严重的情形。"⟩
     methods := [.literal]
     conclusion := "盗窃未遂不作普遍入罪，仅限以数额巨大财物、珍贵文物为盗窃目标或具有其他严重情节三类情形。"
     scopeNote := "普通以数额较大财物为目标的盗窃未遂且无其他严重情节的，不作为犯罪追诉。" },
   [.hugeAmountTarget, .preciousCulturalRelicTarget, .otherSeriousCircumstances]⟩

@[legal_model] def attemptedTheftTriggerTerms :
    LegalModel.EnumerationMapping attemptedTheftTriggers where
  entries := [
    ("数额巨大的财物", [.hugeAmountTarget]),
    ("珍贵文物", [.preciousCulturalRelicTarget]),
    ("其他情节严重", [.otherSeriousCircumstances])]

/-- 盗窃未遂追诉门禁案情。 -/
@[legal_model] structure AttemptedTheftFacts where
  attemptedTheftAct : FactStatus
  targetValueFen : Nat
  targetsFinancialInstitutionHugeCash : FactStatus
  targetsPreciousCulturalRelic : FactStatus
  otherSeriousPlot : FactStatus

/-- 《法释〔2013〕8号》第12条第1款：盗窃未遂追诉门禁判定。目标财物价值未达“数额巨大”且非针对金融机构巨额资金、珍贵文物亦无其他严重情节的，严格排除刑事追诉。 -/
@[legal_model] def evaluateAttemptedTheftProsecution :
    LegalModel (RegionalTheftThresholds → AttemptedTheftFacts → FactStatus) :=
  ⟨{ source := attemptedTheftTriggers.reading.source
     methods := [.literal, .systematic]
     supporting := [
       ⟨validateRegionalThresholds.reading.source, .relatedProvision, "“数额巨大”目标标准依第1条确定的地方标准核定。"⟩]
     conclusion := "确证实施盗窃未遂，且目标价值达地方“数额巨大”标准（或针对金融机构等数额巨大资金目标）、或以珍贵文物为目标、或具其他严重情节的，依法追究刑事责任；否则排除追诉。"
     scopeNote := "未遂犯比照既遂犯从轻或者减轻处罚另依《刑法》总则第23条第2款裁量。"
     externalFacts := ["盗窃目标明确指向的财物数额、目标属性（金融机构巨额现金/珍贵文物）及其他严重情节。"] },
   fun r f =>
     let hugeTarget :=
       (FactStatus.ofBool (decide (r.hugeFloorFen ≤ f.targetValueFen))).or
         f.targetsFinancialInstitutionHugeCash
     f.attemptedTheftAct.and
       (hugeTarget.or (f.targetsPreciousCulturalRelic.or f.otherSeriousPlot))⟩

/-- 《法释〔2013〕8号》第12条第2款既遂与未遂并存时的两类处断原则。 -/
@[legal_model, legal_non_action] inductive MixedCompletionDisposition where
  | followHeavierTier
  | punishAsCompletedAtSameTier
  deriving DecidableEq, Repr

@[legal_model] def mixedCompletionDispositions : LegalModel (List MixedCompletionDisposition) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_8" "最高人民法院、最高人民检察院关于办理盗窃刑事案件适用法律若干问题的解释",
        "2013-04-04", 12, "2"⟩,
        "盗窃既有既遂，又有未遂，分别达到不同量刑幅度的，依照处罚较重的规定处罚；达到同一量刑幅度的，以盗窃罪既遂处罚。"⟩
     methods := [.literal]
     conclusion := "既遂与未遂并存时按两者所达量刑幅度是否相同划分为异档择重与同档按既遂两项处断规则。"
     scopeNote := "输入为既遂部分与未遂部分各自独立核定的法定刑档位。" },
   [.followHeavierTier, .punishAsCompletedAtSameTier]⟩

@[legal_model] def mixedCompletionDispositionTerms :
    LegalModel.EnumerationMapping mixedCompletionDispositions where
  entries := [
    ("依照处罚较重的规定处罚", [.followHeavierTier]),
    ("以盗窃罪既遂处罚", [.punishAsCompletedAtSameTier])]

/-- 《法释〔2013〕8号》第12条第2款：既遂部分档位与未遂部分档位并存时的最终适用档位与处断原则。 -/
@[legal_model] def resolveMixedCompletion :
    LegalModel (TheftSentencingTier → TheftSentencingTier →
      TheftSentencingTier × MixedCompletionDisposition) :=
  ⟨{ source := mixedCompletionDispositions.reading.source
     methods := [.literal]
     supporting := [
       ⟨theftConvictionRoutes.reading.source, .relatedProvision, "量刑幅度对应《刑法》第264条三档法定刑。"⟩]
     conclusion := "既未遂同档时保留该档并以盗窃罪既遂处罚；异档时取较重一档并依照处罚较重的规定处罚。"
     scopeNote := "未遂档高于既遂档（如既遂较大、未遂目标特别巨大）时，适用较重未遂档并结合既遂事实量刑。" },
   fun completedTier attemptedTier =>
     match completedTier, attemptedTier with
     | .basic, .basic => (.basic, .punishAsCompletedAtSameTier)
     | .hugeOrSerious, .hugeOrSerious => (.hugeOrSerious, .punishAsCompletedAtSameTier)
     | .especiallyHugeOrSerious, .especiallyHugeOrSerious =>
       (.especiallyHugeOrSerious, .punishAsCompletedAtSameTier)
     | .especiallyHugeOrSerious, _ => (.especiallyHugeOrSerious, .followHeavierTier)
     | _, .especiallyHugeOrSerious => (.especiallyHugeOrSerious, .followHeavierTier)
     | .hugeOrSerious, .basic => (.hugeOrSerious, .followHeavierTier)
     | .basic, .hugeOrSerious => (.hugeOrSerious, .followHeavierTier)⟩

/-! ### 第三部分核心定理：第7条从宽门禁、第8条亲属出罪与共犯区分、第9条文物映射与第12条未遂边界 -/

/-- 《法释〔2013〕8号》第7条轻微不起诉/免罚门禁充要条件及升档阻断核验。 -/
theorem art7_minorPlot_leniency_gate_iff :
    (∀ f : Art7LeniencyFacts,
      evaluateArt7LeniencyGate.expected f = .established ↔
        f.tier = .basic ∧
        f.pleadsGuiltyAndRepents = .established ∧
        f.restitutionOrCompensation = .established ∧
        f.minorCircumstances = .established ∧
        (f.grounds .statutoryLeniency = .established ∨
          f.grounds .minorShareNonPrincipal = .established ∨
          f.grounds .victimForgiveness = .established ∨
          f.grounds .otherMinorLowHarm = .established)) ∧
    evaluateArt7LeniencyGate.expected
      ⟨.hugeOrSerious, .established, .established, .established, fun _ => .established⟩ = .negated ∧
    evaluateArt7LeniencyGate.expected
      ⟨.especiallyHugeOrSerious, .established, .established, .established, fun _ => .established⟩ = .negated := by
  refine ⟨?_, by decide, by decide⟩
  intro f
  unfold evaluateArt7LeniencyGate
  dsimp only
  split
  · rename_i hBasic
    simp only [hBasic, true_and, both, either, and_assoc, or_assoc]
  · rename_i hNotBasic
    simp [hNotBasic]

/-- 《法释〔2013〕8号》第8条家庭成员与近亲属出罪、追责酌情从宽及非亲属外部共犯阻断定理。 -/
theorem art8_familyTheft_carveOut_and_coOffender_split :
    (∀ f : FamilyTheftFacts,
      (evaluateFamilyTheftCarveOut.expected f).1 = .established ↔
        (f.actorIsFamilyMember = .established ∨ f.actorIsCloseRelative = .established) ∧
        f.obtainedForgiveness = .established ∧
        f.exceptionalProsecutionNeeded = .negated) ∧
    (∀ f : FamilyTheftFacts,
      (evaluateFamilyTheftCarveOut.expected f).2 = .established ↔
        (f.actorIsFamilyMember = .established ∨ f.actorIsCloseRelative = .established) ∧
        (f.obtainedForgiveness = .negated ∨ f.exceptionalProsecutionNeeded = .established)) ∧
    -- 亲属获谅解且无例外事由：出罪成立
    evaluateFamilyTheftCarveOut.expected ⟨.established, .negated, .established, .negated⟩ =
      (.established, .negated) ∧
    -- 亲属未获谅解：不出罪，但追责时适用酌情从宽
    evaluateFamilyTheftCarveOut.expected ⟨.negated, .established, .negated, .negated⟩ =
      (.negated, .established) ∧
    -- 外部非亲属共犯：即便失主出具谅解书，亦既不适用第8条出罪，也不享有第8条亲属从宽
    evaluateFamilyTheftCarveOut.expected ⟨.negated, .negated, .established, .negated⟩ =
      (.negated, .negated) := by
  refine ⟨?_, ?_, by decide, by decide, by decide⟩
  · rintro ⟨a, b, c, d⟩
    cases a <;> cases b <;> cases c <;> cases d <;> decide
  · rintro ⟨a, b, c, d⟩
    cases a <;> cases b <;> cases c <;> cases d <;> decide

/-- 《法释〔2013〕8号》第9条第1款国有馆藏文物三等级与第264条三档量刑的一一对应定理。 -/
theorem stateMuseumRelic_grading_characterization :
    tierOfStateMuseumRelic.expected .generalRelic = .basic ∧
    tierOfStateMuseumRelic.expected .grade3Relic = .hugeOrSerious ∧
    tierOfStateMuseumRelic.expected .grade2OrAboveRelic = .especiallyHugeOrSerious ∧
    (∀ g₁ g₂ : StateMuseumRelicGrade,
      tierOfStateMuseumRelic.expected g₁ = tierOfStateMuseumRelic.expected g₂ → g₁ = g₂) := by
  refine ⟨rfl, rfl, rfl, ?_⟩
  intro g₁ g₂
  cases g₁ <;> cases g₂ <;> decide

/-- 《法释〔2013〕8号》第12条第1款盗窃未遂追诉门禁充要刻画与普通较大数额目标未遂出罪定理（含29,999.99元 vs 30,000.00元±1分边界）。 -/
theorem art12_attemptedTheft_prosecution_iff_and_lowValue_exclusion :
    let stdR : RegionalTheftThresholds := ⟨100_000, 3_000_000, 30_000_000, .established⟩
    (∀ (r : RegionalTheftThresholds) (f : AttemptedTheftFacts),
      evaluateAttemptedTheftProsecution.expected r f = .established ↔
        f.attemptedTheftAct = .established ∧
        (r.hugeFloorFen ≤ f.targetValueFen ∨
          f.targetsFinancialInstitutionHugeCash = .established ∨
          f.targetsPreciousCulturalRelic = .established ∨
          f.otherSeriousPlot = .established)) ∧
    -- 目标达较大标准近30倍（29,999.99元）但差1分未达巨大标准，且无金融机构巨款/珍贵文物/其他严重情节：严格不予追诉
    evaluateAttemptedTheftProsecution.expected stdR
      ⟨.established, 2_999_999, .negated, .negated, .negated⟩ = .negated ∧
    evaluateAttemptedTheftProsecution.expected stdR
      ⟨.established, 3_000_000, .negated, .negated, .negated⟩ = .established ∧
    evaluateAttemptedTheftProsecution.expected stdR
      ⟨.established, 0, .established, .negated, .negated⟩ = .established ∧
    evaluateAttemptedTheftProsecution.expected stdR
      ⟨.established, 0, .negated, .established, .negated⟩ = .established ∧
    evaluateAttemptedTheftProsecution.expected stdR
      ⟨.established, 0, .negated, .negated, .established⟩ = .established := by
  refine ⟨?_, by decide, by decide, by decide, by decide, by decide⟩
  intro r f
  unfold evaluateAttemptedTheftProsecution
  dsimp only
  have hBool : FactStatus.ofBool (decide (r.hugeFloorFen ≤ f.targetValueFen)) = .established ↔
      r.hugeFloorFen ≤ f.targetValueFen := by
    by_cases h : r.hugeFloorFen ≤ f.targetValueFen <;> simp [h, FactStatus.ofBool]
  simp only [both, either, hBool, or_assoc]

/-- 《法释〔2013〕8号》第12条第2款既遂与未遂并存全组合刻画：同档恒从既遂，异档恒从重且对交换对称。 -/
theorem art12_mixedCompletion_concurrence_characterization :
    (∀ t : TheftSentencingTier,
      resolveMixedCompletion.expected t t = (t, .punishAsCompletedAtSameTier)) ∧
    (∀ c a : TheftSentencingTier,
      c ≠ a → (resolveMixedCompletion.expected c a).2 = .followHeavierTier) ∧
    (∀ c a : TheftSentencingTier,
      (resolveMixedCompletion.expected c a).1 = (resolveMixedCompletion.expected a c).1) ∧
    resolveMixedCompletion.expected .basic .hugeOrSerious = (.hugeOrSerious, .followHeavierTier) ∧
    resolveMixedCompletion.expected .hugeOrSerious .especiallyHugeOrSerious =
      (.especiallyHugeOrSerious, .followHeavierTier) := by
  refine ⟨?_, ?_, ?_, rfl, rfl⟩
  · intro t; cases t <;> rfl
  · intro c a; cases c <;> cases a <;> decide
  · intro c a; cases c <;> cases a <;> rfl

/-! ## 四、《法释〔2013〕8号》第14条罚金刑刚性区间与500元以下特殊盗窃文义区间分析 -/

/-- 《法释〔2013〕8号》第14条文义罚金核验：
有正数盗窃数额（`some stolenFen` 且 `0 < stolenFen`）时核验 `100_000 ≤ fineFen ∧ fineFen ≤ 2 * stolenFen`（一千元以上盗窃数额二倍以下）；
没有盗窃数额（`none` 或 `some 0`）或无法计算时核验 `100_000 ≤ fineFen ∧ fineFen ≤ 10_000_000`（一千元以上十万元以下）。 -/
@[legal_model] def art14LiteralFineCheck :
    LegalModel (Option Nat → Nat → FactStatus) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_8" "最高人民法院、最高人民检察院关于办理盗窃刑事案件适用法律若干问题的解释",
        "2013-04-04", 14, "1"⟩,
        "因犯盗窃罪，依法判处罚金刑的，应当在一千元以上盗窃数额的二倍以下判处罚金；没有盗窃数额或者盗窃数额无法计算的，应当在一千元以上十万元以下判处罚金。"⟩
     methods := [.literal]
     supporting := [
       ⟨theftConvictionRoutes.reading.source, .relatedProvision, "对应《刑法》第264条各档“并处或者单处罚金/并处罚金”。"⟩]
     conclusion := "按第14条字面不等式核验罚金：有正数盗窃数额时须满足100,000分≤罚金≤2×盗窃数额；无盗窃数额或无法计算时须满足100,000分≤罚金≤10,000,000分。"
     scopeNote := "当已查明正数盗窃数额但低于500元（50,000分）时，2倍盗窃数额低于1000元下限，文义联立区间为空，详见保底协调模型。"
     assumptions := ["一千元 = 100,000分，十万元 = 10,000,000分；`some 0` 与 `none` 均归入“没有盗窃数额或者盗窃数额无法计算的”。"] },
   fun stolenFen? fineFen =>
     match stolenFen? with
     | some stolenFen =>
       if 0 < stolenFen then
         FactStatus.ofBool (decide (100_000 ≤ fineFen ∧ fineFen ≤ 2 * stolenFen))
       else
         FactStatus.ofBool (decide (100_000 ≤ fineFen ∧ fineFen ≤ 10_000_000))
     | none =>
       FactStatus.ofBool (decide (100_000 ≤ fineFen ∧ fineFen ≤ 10_000_000))⟩

/-- 《法释〔2013〕8号》第14条司法适用保底协调区间 `(最低罚金分, 最高罚金分)`：
以“一千元以上”（`100_000`分）为法定刚性下限，有正数盗窃数额时上限取 `max 100_000 (2 * stolenFen)`，消除500元以下入户、扒窃、多次、携凶案件的区间倒置。 -/
@[legal_model] def art14HarmonizedFineBounds :
    LegalModel (Option Nat → Nat × Nat) :=
  ⟨{ source := art14LiteralFineCheck.reading.source
     methods := [.systematic, .purposive]
     supporting := [
       ⟨theftConvictionRoutes.reading.source, .relatedProvision, "保障入户盗窃、扒窃等小额特殊入罪案件并处或单处罚金的可执行性。"⟩]
     conclusion := "有正数盗窃数额时罚金区间为 `[100_000, max 100_000 (2 * stolenFen)]`，在盗窃额≥500元时与文义区间完全重合，在盗窃额<500元时收敛为1000元法定最低罚金；无盗窃数额或无法计算时为 `[100_000, 10_000_000]`。"
     scopeNote := "仅适用于判处罚金刑的情形；第三档判处没收财产的不适用本条罚金幅度。" },
   fun stolenFen? =>
     match stolenFen? with
     | some stolenFen =>
       if 0 < stolenFen then
         (100_000, max 100_000 (2 * stolenFen))
       else
         (100_000, 10_000_000)
     | none =>
       (100_000, 10_000_000)⟩

/-! ### 第四部分核心定理：第14条小额特殊盗窃文义空集与全数额型盗窃非空一致性证明 -/

/-- 第14条500元以下特殊盗窃文义空集与500元单点收敛定理：
当入户、扒窃、多次或携凶盗窃查明正数数额 `0 < stolenFen < 50_000`（不足500元）时，文义不等式 `100_000 ≤ fineFen ≤ 2 * stolenFen` 无任何自然数解；而在恰好 `50_000` 分（500.00元）处，唯一合法文义罚金为 `100_000` 分（1000.00元）。 -/
theorem art14_literal_sub500yuan_specialRoute_empty_interval :
    (∀ (stolenFen fineFen : Nat),
      0 < stolenFen → stolenFen < 50_000 →
        art14LiteralFineCheck.expected (some stolenFen) fineFen = .negated) ∧
    (∀ fineFen : Nat,
      art14LiteralFineCheck.expected (some 50_000) fineFen = .established ↔ fineFen = 100_000) ∧
    art14HarmonizedFineBounds.expected (some 49_999) = (100_000, 100_000) ∧
    art14HarmonizedFineBounds.expected (some 50_000) = (100_000, 100_000) ∧
    art14HarmonizedFineBounds.expected (some 50_001) = (100_000, 100_002) := by
  refine ⟨?_, ?_, by decide, by decide, by decide⟩
  · intro stolenFen fineFen hPos hLt
    unfold art14LiteralFineCheck
    dsimp only
    have hImp : ¬(100_000 ≤ fineFen ∧ fineFen ≤ 2 * stolenFen) := by omega
    simp [hPos, decide_eq_false hImp, FactStatus.ofBool]
  · intro fineFen
    unfold art14LiteralFineCheck
    dsimp only
    have hPos : (0 : Nat) < 50_000 := by decide
    by_cases hEq : fineFen = 100_000
    · subst hEq; decide
    · have hNot : ¬(100_000 ≤ fineFen ∧ fineFen ≤ 2 * 50_000) := by omega
      simp [hPos, decide_eq_false hNot, FactStatus.ofBool, hEq]

/-- 全数额型（含第2条50%半额）盗窃罚金区间恒非空且文义与保底模型完全重合定理，附无盗窃数额/无法计算1000元至10万元±1分边界。 -/
theorem art14_standard_and_halfAmount_nonempty_agreement :
    (∀ (r : RegionalTheftThresholds) (stolenFen : Nat),
      validateRegionalThresholds.expected r = .established →
      r.largerFloorFen ≤ 2 * stolenFen →
        50_000 ≤ stolenFen ∧
        art14LiteralFineCheck.expected (some stolenFen) (2 * stolenFen) = .established ∧
        (∀ fineFen : Nat,
          art14LiteralFineCheck.expected (some stolenFen) fineFen = .established ↔
            (art14HarmonizedFineBounds.expected (some stolenFen)).1 ≤ fineFen ∧
            fineFen ≤ (art14HarmonizedFineBounds.expected (some stolenFen)).2)) ∧
    -- 无数额（none 与 some 0）1000元（100,000分）与10万元（10,000,000分）±1分边界
    art14LiteralFineCheck.expected none 99_999 = .negated ∧
    art14LiteralFineCheck.expected none 100_000 = .established ∧
    art14LiteralFineCheck.expected none 10_000_000 = .established ∧
    art14LiteralFineCheck.expected none 10_000_001 = .negated ∧
    art14LiteralFineCheck.expected (some 0) 99_999 = .negated ∧
    art14LiteralFineCheck.expected (some 0) 10_000_000 = .established ∧
    art14LiteralFineCheck.expected (some 0) 10_000_001 = .negated ∧
    art14HarmonizedFineBounds.expected none = (100_000, 10_000_000) ∧
    art14HarmonizedFineBounds.expected (some 0) = (100_000, 10_000_000) := by
  refine ⟨?_, by decide, by decide, by decide, by decide, by decide, by decide,
    by decide, by decide, by decide⟩
  intro r stolenFen hValid hHalf
  rw [regionalThresholds_valid_iff] at hValid
  have h50k : 50_000 ≤ stolenFen := by omega
  have hPos : 0 < stolenFen := by omega
  have h100k : 100_000 ≤ 2 * stolenFen := by omega
  have hMax : max 100_000 (2 * stolenFen) = 2 * stolenFen := by omega
  refine ⟨h50k, ?_, ?_⟩
  · unfold art14LiteralFineCheck
    dsimp only
    simp [hPos, h100k, FactStatus.ofBool]
  · intro fineFen
    unfold art14LiteralFineCheck art14HarmonizedFineBounds
    dsimp only
    by_cases hB : 100_000 ≤ fineFen ∧ fineFen ≤ 2 * stolenFen
    · simp [hPos, hMax, FactStatus.ofBool, hB]
    · simp [hPos, hMax, FactStatus.ofBool, hB]

/-! ## 五、第265条盗接通信线路、复制电信码号转致定罪与单位组织盗窃自然人归责 -/

/-- 《刑法》第265条列举的三类涉电信盗窃行为方式。 -/
@[legal_model, legal_non_action] inductive TelecomTheftAct where
  | tapCommunicationLine
  | cloneTelecomCode
  | knowinglyUseTappedOrClonedFacility
  deriving DecidableEq, Repr

@[legal_model] def telecomTheftActs : LegalModel (List TelecomTheftAct) :=
  ⟨{ source := ⟨⟨.registered "cn_08_001", "2024-03-01", 265, "1"⟩,
        "以牟利为目的，盗接他人通信线路、复制他人电信码号或者明知是盗接、复制的电信设备、设施而使用的，依照本法第二百六十四条的规定定罪处罚。"⟩
     methods := [.literal]
     conclusion := "第265条涵盖盗接他人通信线路、复制他人电信码号、明知是盗接复制的电信设备设施而使用三类行为。"
     scopeNote := "盗窃数额依《法释〔2013〕8号》第4条第1款第4、5项按合法用户支付费用、前后月费差额或销赃数额认定。" },
   [.tapCommunicationLine, .cloneTelecomCode, .knowinglyUseTappedOrClonedFacility]⟩

@[legal_model] def telecomTheftActTerms :
    LegalModel.EnumerationMapping telecomTheftActs where
  entries := [
    ("盗接他人通信线路", [.tapCommunicationLine]),
    ("复制他人电信码号", [.cloneTelecomCode]),
    ("电信设备、设施而使用", [.knowinglyUseTappedOrClonedFacility])]

/-- 第265条涉电信盗窃转致评价案情。 -/
@[legal_model] structure TelecomTheftFacts where
  forProfitPurpose : FactStatus
  acts : TelecomTheftAct → FactStatus
  computedTelecomFen : Nat
  repeatedTheft : FactStatus
  otherSeriousPlot : FactStatus
  otherEspeciallySeriousPlot : FactStatus

/-- 《刑法》第265条联读第264条及《法释〔2013〕8号》第4条第1款第4、5项：
严格以“以牟利为目的”为前置要件，满足三类行为之一且达到第264条较大数额（或多次）标准时转依第264条三档定罪处罚。 -/
@[legal_model] def evaluateArt265TelecomTheft :
    LegalModel (RegionalTheftThresholds → TelecomTheftFacts →
      FactStatus × Option TheftSentencingTier) :=
  ⟨{ source := telecomTheftActs.reading.source
     methods := [.literal, .systematic]
     supporting := [
       ⟨theftConvictionRoutes.reading.source, .relatedProvision, "法律效果转致《刑法》第264条定罪处罚。"⟩,
       ⟨⟨⟨.pending "fashi_2013_8" "最高人民法院、最高人民检察院关于办理盗窃刑事案件适用法律若干问题的解释",
          "2013-04-04", 4, "1"⟩,
        "盗窃的数额，按照下列方法认定：\n（一）被盗财物有有效价格证明的，根据有效价格证明认定；无有效价格证明，或者根据价格证明认定盗窃数额明显不合理的，应当按照有关规定委托估价机构估价；\n（二）盗窃外币的，按照盗窃时中国外汇交易中心或者中国人民银行授权机构公布的人民币对该货币的中间价折合成人民币计算；中国外汇交易中心或者中国人民银行授权机构未公布汇率中间价的外币，按照盗窃时境内银行人民币对该货币的中间价折算成人民币，或者该货币在境内银行、国际外汇市场对美元汇率，与人民币对美元汇率中间价进行套算；\n（三）盗窃电力、燃气、自来水等财物，盗窃数量能够查实的，按照查实的数量计算盗窃数额；盗窃数量无法查实的，以盗窃前六个月月均正常用量减去盗窃后计量仪表显示的月均用量推算盗窃数额；盗窃前正常使用不足六个月的，按照正常使用期间的月均用量减去盗窃后计量仪表显示的月均用量推算盗窃数额；\n（四）明知是盗接他人通信线路、复制他人电信码号的电信设备、设施而使用的，按照合法用户为其支付的费用认定盗窃数额；无法直接确认的，以合法用户的电信设备、设施被盗接、复制后的月缴费额减去被盗接、复制前六个月的月均电话费推算盗窃数额；合法用户使用电信设备、设施不足六个月的，按照实际使用的月均电话费推算盗窃数额；\n（五）盗接他人通信线路、复制他人电信码号出售的，按照销赃数额认定盗窃数额。"⟩,
        .authoritativeInterpretation, "涉电信盗窃行为的盗窃数额认定方法。"⟩]
     conclusion := "以牟利为目的、实施三类法定行为之一且达到第264条较大数额（或多次）门槛时，按第264条三档定罪量刑；欠缺牟利目的则不构成第265条犯罪。"
     scopeNote := "擅自经营国际电信业务等扰乱电信市场秩序另涉非法经营罪竞合问题不在本模型内展开。"
     externalFacts := ["以牟利为目的主观状态、涉电信行为种类及依第4条第1款第4、5项核定的数额。"] },
   fun r f =>
     let anyAct :=
       ((f.acts .tapCommunicationLine).or (f.acts .cloneTelecomCode)).or
         (f.acts .knowinglyUseTappedOrClonedFacility)
     let entry :=
       (FactStatus.ofBool (decide (r.largerFloorFen ≤ f.computedTelecomFen))).or f.repeatedTheft
     let convicted := (f.forProfitPurpose.and anyAct).and entry
     let espHuge :=
       (FactStatus.ofBool (decide (r.especiallyHugeFloorFen ≤ f.computedTelecomFen))).or
         f.otherEspeciallySeriousPlot
     let huge :=
       (FactStatus.ofBool (decide (r.hugeFloorFen ≤ f.computedTelecomFen))).or
         f.otherSeriousPlot
     let tier :=
       if espHuge = .established then some TheftSentencingTier.especiallyHugeOrSerious
       else if huge = .established then some .hugeOrSerious
       else some .basic
     if convicted = .established then (.established, tier) else (convicted, none)⟩

/-- 《高检发释字〔2002〕5号》单位有关人员为谋取单位利益组织实施盗窃案情。 -/
@[legal_model] structure Spp2002UnitTheftFacts where
  unitPersonnelOrganizedTheft : FactStatus
  forUnitBenefit : FactStatus
  seriousCircumstances : FactStatus

/-- 《高检发释字〔2002〕5号》：单位有关人员为谋取单位利益组织实施盗窃行为，情节严重的，单位本身不构成盗窃罪（第1项恒为 `.negated`），直接责任人员依《刑法》第264条以盗窃罪追究个人刑事责任。 -/
@[legal_model] def evaluateSpp2002UnitTheftAttribution :
    LegalModel (Spp2002UnitTheftFacts → FactStatus × FactStatus) :=
  ⟨{ source := ⟨⟨.pending "gaojianfashizi_2002_5" "最高人民检察院关于单位有关人员组织实施盗窃行为如何适用法律问题的批复",
        "2002-08-09", ArticleId.body, "4"⟩,
        "单位有关人员为谋取单位利益组织实施盗窃行为，情节严重的，应当依照刑法第二百六十四条的规定以盗窃罪追究直接责任人员的刑事责任。"⟩
     methods := [.literal, .systematic]
     supporting := [
       ⟨theftConvictionRoutes.reading.source, .relatedProvision, "第264条未规定单位犯罪，依法对直接责任人员按自然人盗窃罪定罪处罚。"⟩]
     conclusion := "返回值 `(单位本身盗窃罪责任, 直接责任人员第264条刑事责任)`：单位本身恒不构成盗窃罪，为谋取单位利益不阻却直接责任人员在情节严重时承担第264条个人刑责。"
     scopeNote := "结合《刑法》总则第30条罪刑法定原则，法律未规定为单位犯罪的，不以单位犯罪论处。"
     externalFacts := ["单位人员组织实施盗窃事实、谋取单位利益目的及情节严重程度。"] },
   fun f =>
     (.negated,
      (f.unitPersonnelOrganizedTheft.and f.forUnitBenefit).and f.seriousCircumstances)⟩

/-- 《法释〔2013〕8号》第13条单位组织、指使盗窃时承担个人刑事责任的三类自然人角色。 -/
@[legal_model, legal_non_action] inductive UnitTheftAccountableRole where
  | organizer
  | instigator
  | directPerpetrator
  deriving DecidableEq, Repr

@[legal_model] def unitTheftAccountableRoles : LegalModel (List UnitTheftAccountableRole) :=
  ⟨{ source := ⟨⟨.pending "fashi_2013_8" "最高人民法院、最高人民检察院关于办理盗窃刑事案件适用法律若干问题的解释",
        "2013-04-04", 13, "1"⟩,
        "单位组织、指使盗窃，符合刑法第二百六十四条及本解释有关规定的，以盗窃罪追究组织者、指使者、直接实施者的刑事责任。"⟩
     methods := [.literal]
     conclusion := "单位组织、指使盗窃时，依法追究组织者、指使者、直接实施者三类自然人的盗窃罪刑事责任。"
     scopeNote := "未参与组织、指使或实施的单位其他人员不因单位身份被连带归责。" },
   [.organizer, .instigator, .directPerpetrator]⟩

@[legal_model] def unitTheftAccountableRoleTerms :
    LegalModel.EnumerationMapping unitTheftAccountableRoles where
  entries := [
    ("组织者", [.organizer]),
    ("指使者", [.instigator]),
    ("直接实施者", [.directPerpetrator])]

/-- 《法释〔2013〕8号》第13条单位组织、指使盗窃分角色追责案情。 -/
@[legal_model] structure Art13UnitTheftFacts where
  unitOrganizedOrInstigated : FactStatus
  meetsArt264AndInterpStandards : FactStatus
  roleParticipated : UnitTheftAccountableRole → FactStatus

/-- 《法释〔2013〕8号》第13条：单位组织、指使盗窃符合第264条及本解释规定的，按各自然人在组织、指使、直接实施中的实际参与状态逐一追究盗窃罪刑责。 -/
@[legal_model] def evaluateArt13UnitRoleLiability :
    LegalModel (Art13UnitTheftFacts → UnitTheftAccountableRole → FactStatus) :=
  ⟨{ source := unitTheftAccountableRoles.reading.source
     methods := [.literal, .systematic]
     supporting := [
       ⟨theftConvictionRoutes.reading.source, .relatedProvision, "转依《刑法》第264条追究自然人盗窃罪刑事责任。"⟩,
       ⟨evaluateSpp2002UnitTheftAttribution.reading.source, .authoritativeInterpretation, "延续单位实施盗窃追究相关责任自然人刑责的司法口径。"⟩]
     conclusion := "单位组织或指使盗窃、达到第264条及盗窃解释定罪标准且该主体具备对应组织者/指使者/直接实施者参与事实时，个人盗窃罪责任成立。"
     scopeNote := "各参与人之间的主从犯区分另依《刑法》总则共同犯罪条款核定。"
     externalFacts := ["单位组织或指使事实、盗窃数额/情节达标事实及具体人员的角色参与事实。"] },
   fun f role =>
     (f.unitOrganizedOrInstigated.and f.meetsArt264AndInterpStandards).and
       (f.roleParticipated role)⟩

/-! ### 第五部分核心定理：第265条牟利目的刚性门禁与单位组织盗窃自然人归责刻画 -/

/-- 第265条盗接通信线路、复制电信码号转致第264条定罪的完整充要条件。 -/
theorem art265_telecomTheft_forProfit_and_conversion_iff
    (r : RegionalTheftThresholds) (f : TelecomTheftFacts) :
    (evaluateArt265TelecomTheft.expected r f).1 = .established ↔
      f.forProfitPurpose = .established ∧
      (f.acts .tapCommunicationLine = .established ∨
        f.acts .cloneTelecomCode = .established ∨
        f.acts .knowinglyUseTappedOrClonedFacility = .established) ∧
      (r.largerFloorFen ≤ f.computedTelecomFen ∨ f.repeatedTheft = .established) := by
  have hBool : FactStatus.ofBool (decide (r.largerFloorFen ≤ f.computedTelecomFen)) = .established ↔
      r.largerFloorFen ≤ f.computedTelecomFen := by
    by_cases h : r.largerFloorFen ≤ f.computedTelecomFen <;> simp [h, FactStatus.ofBool]
  unfold evaluateArt265TelecomTheft
  dsimp only
  split
  · rename_i hConv
    simp only [both, either, hBool, and_assoc, or_assoc] at hConv
    constructor
    · intro _; exact hConv
    · intro _
      split
      · rfl
      · split <;> rfl
  · rename_i hNotConv
    constructor
    · intro h; exact False.elim (hNotConv h)
    · intro hRhs
      exfalso
      apply hNotConv
      simp only [both, either, hBool, and_assoc, or_assoc]
      exact hRhs

/-- 第265条欠缺“以牟利为目的”任意数额出罪定理，以及涉电信盗窃转致第264条三档±1分边界核验。 -/
theorem art265_without_profit_excluded_and_tier_boundaries :
    let stdR : RegionalTheftThresholds := ⟨100_000, 3_000_000, 30_000_000, .established⟩
    let tapOnly : TelecomTheftAct → FactStatus :=
      fun a => if a = .tapCommunicationLine then .established else .negated
    let mkTelecom := fun (profit : FactStatus) (fen : Nat) =>
      TelecomTheftFacts.mk profit tapOnly fen .negated .negated .negated
    -- 欠缺“以牟利为目的”（`.negated`）时，无论电信费用数额多大均严格不构成第265条犯罪
    (∀ (r : RegionalTheftThresholds) (f : TelecomTheftFacts),
      f.forProfitPurpose = .negated →
        evaluateArt265TelecomTheft.expected r f = (.negated, none)) ∧
    evaluateArt265TelecomTheft.expected stdR (mkTelecom .negated 100_000_000) = (.negated, none) ∧
    evaluateArt265TelecomTheft.expected stdR (mkTelecom .established 99_999) = (.negated, none) ∧
    evaluateArt265TelecomTheft.expected stdR (mkTelecom .established 100_000) =
      (.established, some .basic) ∧
    evaluateArt265TelecomTheft.expected stdR (mkTelecom .established 2_999_999) =
      (.established, some .basic) ∧
    evaluateArt265TelecomTheft.expected stdR (mkTelecom .established 3_000_000) =
      (.established, some .hugeOrSerious) ∧
    evaluateArt265TelecomTheft.expected stdR (mkTelecom .established 29_999_999) =
      (.established, some .hugeOrSerious) ∧
    evaluateArt265TelecomTheft.expected stdR (mkTelecom .established 30_000_000) =
      (.established, some .especiallyHugeOrSerious) := by
  refine ⟨?_, by decide, by decide, by decide, by decide, by decide, by decide, by decide⟩
  intro r f hNoProfit
  unfold evaluateArt265TelecomTheft
  dsimp only
  simp [hNoProfit, FactStatus.and]

/-- 《高检发释字〔2002〕5号》与《法释〔2013〕8号》第13条单位组织实施盗窃归责定理：
单位本身恒不构成盗窃罪，“为谋取单位利益”不免除直接责任人员刑责，且组织者、指使者、直接实施者按各自参与事实独立追责。 -/
theorem unitOrganizedTheft_individual_attribution_characterization :
    (∀ f : Spp2002UnitTheftFacts,
      (evaluateSpp2002UnitTheftAttribution.expected f).1 = .negated ∧
      ((evaluateSpp2002UnitTheftAttribution.expected f).2 = .established ↔
        f.unitPersonnelOrganizedTheft = .established ∧
        f.forUnitBenefit = .established ∧
        f.seriousCircumstances = .established)) ∧
    (∀ (f : Art13UnitTheftFacts) (role : UnitTheftAccountableRole),
      evaluateArt13UnitRoleLiability.expected f role = .established ↔
        f.unitOrganizedOrInstigated = .established ∧
        f.meetsArt264AndInterpStandards = .established ∧
        f.roleParticipated role = .established) ∧
    evaluateSpp2002UnitTheftAttribution.expected ⟨.established, .established, .established⟩ =
      (.negated, .established) ∧
    (let f13 : Art13UnitTheftFacts :=
       ⟨.established, .established,
        fun role => if role = .directPerpetrator then .negated else .established⟩
     evaluateArt13UnitRoleLiability.expected f13 .organizer = .established ∧
     evaluateArt13UnitRoleLiability.expected f13 .instigator = .established ∧
     evaluateArt13UnitRoleLiability.expected f13 .directPerpetrator = .negated) := by
  refine ⟨?_, ?_, by decide, by decide⟩
  · intro f
    unfold evaluateSpp2002UnitTheftAttribution
    dsimp only
    simp only [both, true_and, and_assoc]
  · intro f role
    unfold evaluateArt13UnitRoleLiability
    dsimp only
    simp only [both, and_assoc]

-- 法源条号、款号、说明完整性与枚举原文词项核验回归，防止主引或辅引漂移。
example :
    let positions := fun (r : Interpretation.Reading LawSource.SourceText) =>
      (r.source :: r.supporting.map (·.source)).map fun t =>
        (t.provision.article, t.provision.paragraph)
    [theftConvictionRoutes.reading,
     theftSentencingTiers.reading,
     theftTierCustodialBounds.reading,
     validateRegionalThresholds.reading,
     evaluateRepeatedTheft.reading,
     evaluateBurglary.reading,
     deadlyWeaponKinds.reading,
     evaluateArmedTheft.reading,
     evaluatePickpocketing.reading,
     halfThresholdFactors.reading,
     evalHalfEntryEligibility.reading,
     evalArt6HalfEscalationFactor.reading,
     evaluateCompletedTheft.reading,
     minorPlotLeniencyGrounds.reading,
     evaluateArt7LeniencyGate.reading,
     familyTargetRelations.reading,
     evaluateFamilyTheftCarveOut.reading,
     stateMuseumRelicGrades.reading,
     tierOfStateMuseumRelic.reading,
     attemptedTheftTriggers.reading,
     evaluateAttemptedTheftProsecution.reading,
     mixedCompletionDispositions.reading,
     resolveMixedCompletion.reading,
     art14LiteralFineCheck.reading,
     art14HarmonizedFineBounds.reading,
     telecomTheftActs.reading,
     evaluateArt265TelecomTheft.reading,
     evaluateSpp2002UnitTheftAttribution.reading,
     unitTheftAccountableRoles.reading,
     evaluateArt13UnitRoleLiability.reading].map positions =
    [[(264, "1")],
     [(264, "1")],
     [(264, "1")],
     [(1, "1"), (1, "2")],
     [(3, "1"), (264, "1")],
     [(3, "2"), (264, "1")],
     [(3, "3")],
     [(3, "3"), (264, "1")],
     [(3, "4"), (264, "1")],
     [(2, "1")],
     [(2, "1")],
     [(6, "1"), (2, "1"), (264, "1")],
     [(264, "1"), (1, "1"), (2, "1"), (6, "1")],
     [(7, "1")],
     [(7, "1"), (264, "1")],
     [(8, "1")],
     [(8, "1"), (264, "1")],
     [(9, "1")],
     [(9, "1"), (264, "1")],
     [(12, "1")],
     [(12, "1"), (1, "1")],
     [(12, "2")],
     [(12, "2"), (264, "1")],
     [(14, "1"), (264, "1")],
     [(14, "1"), (264, "1")],
     [(265, "1")],
     [(265, "1"), (264, "1"), (4, "1")],
     [(ArticleId.body, "4"), (264, "1")],
     [(13, "1")],
     [(13, "1"), (264, "1"), (ArticleId.body, "4")]] := rfl

end CnLaw.Semantics.Criminal.GeneralProvisions.Theft
